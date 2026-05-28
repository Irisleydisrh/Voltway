import '../core/database/database_connection.dart';
import '../models/support.dart';

class SupportService {
  final DatabaseConnection _db;

  SupportService(this._db);

  // ============================================
  // MÉTODOS FALTANTES REQUERIDOS POR LAS RUTAS
  // ============================================

  /// Get all tickets with optional filters
  Future<List<SupportTicket>> getAllTickets({
    String? status,
    String? priority,
    String? category,
    int? limit,
    int? offset,
  }) async {
    var query = 'SELECT * FROM support_tickets WHERE 1=1';
    final params = <String, dynamic>{};

    if (status != null) {
      query += ' AND status = @status';
      params['status'] = status;
    }

    if (priority != null) {
      query += ' AND priority = @priority';
      params['priority'] = priority;
    }

    if (category != null) {
      query += ' AND category = @category';
      params['category'] = category;
    }

    query += ' ORDER BY created_at DESC';

    if (limit != null) {
      query += ' LIMIT @limit';
      params['limit'] = limit;
    }

    if (offset != null) {
      query += ' OFFSET @offset';
      params['offset'] = offset;
    }

    final result = await _db.query(query, substitutionValues: params);

    return result.map((row) => _mapRowToTicket(row)).toList();
  }

  /// Get all tickets with admin filters (by SupportStatus/SupportPriority)
  Future<List<SupportTicket>> getAllTicketsAdmin({
    SupportStatus? status,
    SupportPriority? priority,
    String? assignedTo,
    int? limit,
    int? offset,
  }) async {
    var query = '''
      SELECT st.id, st.user_id, st.station_id, st.session_id, st.subject, st.description,
             st.category, st.priority, st.status, st.assigned_to, st.tags,
             st.created_at, st.updated_at, st.resolved_at,
             u.first_name, u.last_name, u.email
      FROM support_tickets st
      JOIN users u ON st.user_id = u.id
      WHERE 1=1
    ''';

    final substitutionValues = <String, dynamic>{};

    if (status != null) {
      query += ' AND st.status = @status';
      substitutionValues['status'] = status.value;
    }

    if (priority != null) {
      query += ' AND st.priority = @priority';
      substitutionValues['priority'] = priority.value;
    }

    if (assignedTo != null) {
      query += ' AND st.assigned_to = @assigned_to';
      substitutionValues['assigned_to'] = assignedTo;
    }

    query += ' ORDER BY st.priority DESC, st.created_at DESC';

    if (limit != null) {
      query += ' LIMIT @limit';
      substitutionValues['limit'] = limit;
    }

    if (offset != null) {
      query += ' OFFSET @offset';
      substitutionValues['offset'] = offset;
    }

    final result =
        await _db.query(query, substitutionValues: substitutionValues);
    final tickets = <SupportTicket>[];

    for (final row in result) {
      final ticket = SupportTicket(
        id: row[0] as String,
        userId: row[1] as String,
        stationId: row[2] as String?,
        sessionId: row[3] as String?,
        subject: row[4] as String,
        description: row[5] as String,
        category: SupportCategory.fromString(row[6] as String),
        priority: SupportPriority.fromString(row[7] as String),
        status: SupportStatus.fromString(row[8] as String),
        assignedTo: row[9] as String?,
        tags: (row[10] as List?)?.cast<String>() ?? [],
        messages: [],
        createdAt: row[11] as DateTime,
        updatedAt: row[12] as DateTime,
        resolvedAt: row[13] as DateTime?,
      );
      tickets.add(ticket);
    }

    return tickets;
  }

  /// Get user's tickets
  Future<List<SupportTicket>> getUserTickets(String userId) async {
    final result = await _db.query('''
      SELECT * FROM support_tickets 
      WHERE user_id = @user_id 
      ORDER BY created_at DESC
    ''', substitutionValues: {'user_id': userId});

    return result.map((row) => _mapRowToTicket(row)).toList();
  }

  /// Update ticket status
  Future<SupportTicket> updateTicketStatus(
    String ticketId,
    SupportStatus status, {
    String? assignedTo,
    String? resolution,
  }) async {
    final updateFields = <String>[
      'status = @status',
      'updated_at = @updated_at'
    ];
    final params = <String, dynamic>{
      'id': ticketId,
      'status': status.value,
      'updated_at': DateTime.now(),
    };

    if (assignedTo != null) {
      updateFields.add('assigned_to = @assigned_to');
      params['assigned_to'] = assignedTo;
    }

    await _db.query(
      'UPDATE support_tickets SET ${updateFields.join(', ')} WHERE id = @id',
      substitutionValues: params,
    );

    // Add resolution message if provided
    if (resolution != null) {
      await addMessage(
        ticketId: ticketId,
        senderId: assignedTo ?? 'system',
        senderType: 'support',
        message: resolution,
        isInternal: false,
      );
    }

    final ticket = await getTicketById(ticketId);
    if (ticket == null) {
      throw Exception('Ticket not found');
    }
    return ticket;
  }

  /// Assign ticket to admin/agent
  Future<SupportTicket> assignTicket(
    String ticketId,
    String assignedTo,
  ) async {
    await _db.query('''
      UPDATE support_tickets 
      SET assigned_to = @assigned_to, status = @status, updated_at = @updated_at
      WHERE id = @id
    ''', substitutionValues: {
      'id': ticketId,
      'assigned_to': assignedTo,
      'status': SupportStatus.inProgress.value,
      'updated_at': DateTime.now(),
    });

    final ticket = await getTicketById(ticketId);
    if (ticket == null) {
      throw Exception('Ticket not found');
    }
    return ticket;
  }

  /// Resolve a ticket
  Future<SupportTicket> resolveTicket(String ticketId,
      {String? resolution}) async {
    await _db.query('''
      UPDATE support_tickets 
      SET status = @status, resolved_at = @resolved_at, updated_at = @updated_at
      WHERE id = @id
    ''', substitutionValues: {
      'id': ticketId,
      'status': SupportStatus.resolved.value,
      'resolved_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    final ticket = await getTicketById(ticketId);
    if (ticket == null) {
      throw Exception('Ticket not found');
    }
    return ticket;
  }

  /// Close a ticket
  Future<SupportTicket> closeTicket(String ticketId) async {
    return await updateTicketStatus(ticketId, SupportStatus.closed);
  }

  /// Add message to ticket
  Future<SupportMessage> addMessage({
    required String ticketId,
    required String senderId,
    required String senderType,
    required String message,
    List<String>? attachments,
    bool isInternal = false,
  }) async {
    final messageId = 'message_${DateTime.now().millisecondsSinceEpoch}';

    await _db.query('''
      INSERT INTO support_messages (
        id, ticket_id, sender_id, sender_type, message, attachments, is_internal, created_at
      ) VALUES (
        @id, @ticket_id, @sender_id, @sender_type, @message, @attachments, @is_internal, @created_at
      )
    ''', substitutionValues: {
      'id': messageId,
      'ticket_id': ticketId,
      'sender_id': senderId,
      'sender_type': senderType,
      'message': message,
      'attachments': attachments,
      'is_internal': isInternal,
      'created_at': DateTime.now(),
    });

    // Update ticket's updated_at
    await _db.query(
      'UPDATE support_tickets SET updated_at = @updated_at WHERE id = @id',
      substitutionValues: {'id': ticketId, 'updated_at': DateTime.now()},
    );

    return SupportMessage(
      id: messageId,
      ticketId: ticketId,
      senderId: senderId,
      senderType: senderType,
      message: message,
      attachments: attachments,
      isInternal: isInternal,
      createdAt: DateTime.now(),
    );
  }

  /// Get ticket messages
  Future<List<SupportMessage>> getTicketMessages(String ticketId,
      {bool includeInternal = true}) async {
    var query = '''
      SELECT id, ticket_id, sender_id, sender_type, message, attachments, is_internal, created_at
      FROM support_messages
      WHERE ticket_id = @ticket_id
    ''';

    if (!includeInternal) {
      query += ' AND is_internal = false';
    }

    query += ' ORDER BY created_at ASC';

    final result =
        await _db.query(query, substitutionValues: {'ticket_id': ticketId});

    return result
        .map((row) => SupportMessage(
              id: row[0].toString(),
              ticketId: row[1].toString(),
              senderId: row[2].toString(),
              senderType: row[3].toString(),
              message: row[4].toString(),
              attachments: row[5] as List<String>?,
              isInternal: row[6] as bool? ?? false,
              createdAt: row[7] as DateTime,
            ))
        .toList();
  }

  /// Get ticket statistics (optionally filtered by date range)
  Future<Map<String, dynamic>> getTicketStats({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final result = await _db.query('''
      SELECT
        COUNT(*) as total,
        COUNT(CASE WHEN status = 'open' THEN 1 END) as open,
        COUNT(CASE WHEN status = 'pending' THEN 1 END) as pending,
        COUNT(CASE WHEN status = 'in_progress' THEN 1 END) as in_progress,
        COUNT(CASE WHEN status = 'resolved' THEN 1 END) as resolved,
        COUNT(CASE WHEN status = 'closed' THEN 1 END) as closed,
        COUNT(CASE WHEN priority = 'urgent' THEN 1 END) as urgent,
        COUNT(CASE WHEN priority = 'high' THEN 1 END) as high
      FROM support_tickets
    ''');

    if (result.isEmpty) {
      return {
        'total': 0,
        'open': 0,
        'pending': 0,
        'inProgress': 0,
        'resolved': 0,
        'closed': 0,
        'urgent': 0,
        'high': 0,
      };
    }

    final row = result.first;
    return {
      'total': row[0] as int? ?? 0,
      'open': row[1] as int? ?? 0,
      'pending': row[2] as int? ?? 0,
      'inProgress': row[3] as int? ?? 0,
      'resolved': row[4] as int? ?? 0,
      'closed': row[5] as int? ?? 0,
      'urgent': row[6] as int? ?? 0,
      'high': row[7] as int? ?? 0,
    };
  }

  /// Get available categories
  Future<List<Map<String, String>>> getCategories() async {
    return [
      {'value': 'technical_issue', 'name': 'Technical Issue'},
      {'value': 'billing', 'name': 'Billing'},
      {'value': 'station_problem', 'name': 'Station Problem'},
      {'value': 'account_issue', 'name': 'Account Issue'},
      {'value': 'feature_request', 'name': 'Feature Request'},
      {'value': 'general_inquiry', 'name': 'General Inquiry'},
      {'value': 'emergency', 'name': 'Emergency'},
    ];
  }

  /// Get available priorities
  Future<List<Map<String, String>>> getPriorities() async {
    return [
      {'value': 'low', 'name': 'Low'},
      {'value': 'medium', 'name': 'Medium'},
      {'value': 'high', 'name': 'High'},
      {'value': 'urgent', 'name': 'Urgent'},
    ];
  }

  /// Map row to SupportTicket
  SupportTicket _mapRowToTicket(List<dynamic> row) {
    return SupportTicket(
      id: row[0].toString(),
      userId: row[1].toString(),
      stationId: row[2]?.toString(),
      sessionId: row[3]?.toString(),
      subject: row[4].toString(),
      description: row[5].toString(),
      category: SupportCategory.fromString(row[6].toString()),
      priority: SupportPriority.fromString(row[7].toString()),
      status: SupportStatus.fromString(row[8].toString()),
      assignedTo: row[9]?.toString(),
      tags: (row[10] as List?)?.cast<String>() ?? [],
      createdAt: row[12] as DateTime,
      updatedAt: row[13] as DateTime,
      resolvedAt: row[14] as DateTime?,
    );
  }

  // ============================================
  // MÉTODOS EXISTENTES
  // ============================================

  /// Create a new support ticket
  Future<SupportTicket> createTicket({
    required String userId,
    required String subject,
    required String description,
    required SupportCategory category,
    required SupportPriority priority,
    String? stationId,
    String? sessionId,
    List<String>? tags,
  }) async {
    final ticketId = 'ticket_${DateTime.now().millisecondsSinceEpoch}';

    await _db.query('''
      INSERT INTO support_tickets (
        id, user_id, station_id, session_id, subject, description,
        category, priority, status, tags, created_at, updated_at
      ) VALUES (
        @id, @user_id, @station_id, @session_id, @subject, @description,
        @category, @priority, @status, @tags, @created_at, @updated_at
      )
    ''', substitutionValues: {
      'id': ticketId,
      'user_id': userId,
      'station_id': stationId,
      'session_id': sessionId,
      'subject': subject,
      'description': description,
      'category': category.value,
      'priority': priority.value,
      'status': SupportStatus.open.value,
      'tags': tags,
      'created_at': DateTime.now(),
      'updated_at': DateTime.now(),
    });

    final ticket = await getTicketById(ticketId);
    if (ticket == null) {
      throw Exception('Failed to create support ticket');
    }

    return ticket;
  }

  /// Get ticket by ID
  Future<SupportTicket?> getTicketById(String ticketId) async {
    final result = await _db.query('''
      SELECT st.id, st.user_id, st.station_id, st.session_id, st.subject, st.description,
             st.category, st.priority, st.status, st.assigned_to, st.tags,
             st.created_at, st.updated_at, st.resolved_at,
             u.first_name, u.last_name, u.email,
             s.name as station_name,
             cs.start_time as session_start_time
      FROM support_tickets st
      JOIN users u ON st.user_id = u.id
      LEFT JOIN stations s ON st.station_id = s.id
      LEFT JOIN charging_sessions cs ON st.session_id = cs.id
      WHERE st.id = @id
    ''', substitutionValues: {'id': ticketId});

    if (result.isEmpty) {
      return null;
    }

    final row = result.first;

    // Get messages for this ticket
    final messagesResult = await _db.query('''
      SELECT id, ticket_id, sender_id, sender_type, message, attachments, is_internal, created_at
      FROM support_messages
      WHERE ticket_id = @ticket_id
      ORDER BY created_at ASC
    ''', substitutionValues: {'ticket_id': ticketId});

    final messages = messagesResult
        .map((msgRow) => SupportMessage(
              id: msgRow[0] as String,
              ticketId: msgRow[1] as String,
              senderId: msgRow[2] as String,
              senderType: msgRow[3] as String,
              message: msgRow[4] as String,
              attachments: (msgRow[5] as List?)?.cast<String>(),
              isInternal: msgRow[6] as bool,
              createdAt: msgRow[7] as DateTime,
            ))
        .toList();

    return SupportTicket(
      id: row[0] as String,
      userId: row[1] as String,
      stationId: row[2] as String?,
      sessionId: row[3] as String?,
      subject: row[4] as String,
      description: row[5] as String,
      category: SupportCategory.fromString(row[6] as String),
      priority: SupportPriority.fromString(row[7] as String),
      status: SupportStatus.fromString(row[8] as String),
      assignedTo: row[9] as String?,
      tags: (row[10] as List?)?.cast<String>() ?? [],
      messages: messages,
      createdAt: row[11] as DateTime,
      updatedAt: row[12] as DateTime,
      resolvedAt: row[13] as DateTime?,
    );
  }

  /// Update ticket priority
  Future<void> updateTicketPriority(
      String ticketId, SupportPriority priority) async {
    await _db.query(
      'UPDATE support_tickets SET priority = @priority, updated_at = @updated_at WHERE id = @id',
      substitutionValues: {
        'id': ticketId,
        'priority': priority.value,
        'updated_at': DateTime.now(),
      },
    );
  }

  /// Add tags to ticket
  Future<void> addTags(String ticketId, List<String> tags) async {
    // Get current tags
    final currentTags = await _db.query(
      'SELECT tags FROM support_tickets WHERE id = @id',
      substitutionValues: {'id': ticketId},
    );

    if (currentTags.isEmpty) {
      throw Exception('Ticket not found');
    }

    final existingTags = (currentTags.first[0] as List?)?.cast<String>() ?? [];
    final updatedTags = {...existingTags, ...tags}.toList();

    await _db.query(
      'UPDATE support_tickets SET tags = @tags, updated_at = @updated_at WHERE id = @id',
      substitutionValues: {
        'id': ticketId,
        'tags': updatedTags,
        'updated_at': DateTime.now(),
      },
    );
  }

  /// Search tickets
  Future<List<SupportTicket>> searchTickets(
    String query, {
    SupportStatus? status,
    SupportCategory? category,
    int? limit,
    int? offset,
  }) async {
    var searchQuery = '''
      SELECT st.id, st.user_id, st.station_id, st.session_id, st.subject, st.description,
             st.category, st.priority, st.status, st.assigned_to, st.tags,
             st.created_at, st.updated_at, st.resolved_at,
             u.first_name, u.last_name, u.email
      FROM support_tickets st
      JOIN users u ON st.user_id = u.id
      WHERE (st.subject ILIKE @query OR st.description ILIKE @query OR u.email ILIKE @query)
    ''';

    final substitutionValues = <String, dynamic>{'query': '%$query%'};

    if (status != null) {
      searchQuery += ' AND st.status = @status';
      substitutionValues['status'] = status.value;
    }

    if (category != null) {
      searchQuery += ' AND st.category = @category';
      substitutionValues['category'] = category.value;
    }

    searchQuery += ' ORDER BY st.created_at DESC';

    if (limit != null) {
      searchQuery += ' LIMIT @limit';
      substitutionValues['limit'] = limit;
    }

    if (offset != null) {
      searchQuery += ' OFFSET @offset';
      substitutionValues['offset'] = offset;
    }

    final result =
        await _db.query(searchQuery, substitutionValues: substitutionValues);
    final tickets = <SupportTicket>[];

    for (final row in result) {
      final ticket = SupportTicket(
        id: row[0] as String,
        userId: row[1] as String,
        stationId: row[2] as String?,
        sessionId: row[3] as String?,
        subject: row[4] as String,
        description: row[5] as String,
        category: SupportCategory.fromString(row[6] as String),
        priority: SupportPriority.fromString(row[7] as String),
        status: SupportStatus.fromString(row[8] as String),
        assignedTo: row[9] as String?,
        tags: (row[10] as List?)?.cast<String>() ?? [],
        messages: [],
        createdAt: row[11] as DateTime,
        updatedAt: row[12] as DateTime,
        resolvedAt: row[13] as DateTime?,
      );
      tickets.add(ticket);
    }

    return tickets;
  }
}
