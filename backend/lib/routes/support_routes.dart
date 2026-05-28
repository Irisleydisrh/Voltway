import 'dart:convert';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import '../services/support_service.dart';
import '../models/support.dart';
import '../middleware/auth_middleware.dart';

class SupportRoutes {
  final Router router;
  final SupportService _supportService;
  final AuthMiddleware _authMiddleware;

  SupportRoutes(this._supportService, this._authMiddleware)
      : router = Router() {
    _setupRoutes();
  }

  void _setupRoutes() {
    // GET /api/support/tickets
    router.get('/tickets', _authMiddleware.middleware(_getUserTicketsHandler));

    // POST /api/support/tickets
    router.post('/tickets', _authMiddleware.middleware(_createTicketHandler));

    // GET /api/support/tickets/<id>
    router.get(
        '/tickets/<id>', _authMiddleware.middleware(_getTicketByIdHandler));

    // PUT /api/support/tickets/<id>
    router.put(
        '/tickets/<id>', _authMiddleware.middleware(_updateTicketHandler));

    // DELETE /api/support/tickets/<id>
    router.delete(
        '/tickets/<id>', _authMiddleware.middleware(_closeTicketHandler));

    // POST /api/support/tickets/<id>/messages
    router.post('/tickets/<id>/messages',
        _authMiddleware.middleware(_addMessageHandler));

    // GET /api/support/tickets/<id>/messages
    router.get('/tickets/<id>/messages',
        _authMiddleware.middleware(_getTicketMessagesHandler));

    // PUT /api/support/tickets/<id>/assign
    router.put('/tickets/<id>/assign',
        _authMiddleware.requireAdmin(_assignTicketHandler));

    // PUT /api/support/tickets/<id>/status
    router.put('/tickets/<id>/status',
        _authMiddleware.requireAdmin(_updateTicketStatusHandler));

    // GET /api/support/tickets/admin
    router.get(
        '/tickets/admin', _authMiddleware.requireAdmin(_getAllTicketsHandler));

    // GET /api/support/search
    router.get('/search', _authMiddleware.middleware(_searchTicketsHandler));

    // GET /api/support/stats
    router.get('/stats', _authMiddleware.requireAdmin(_getSupportStatsHandler));

    // GET /api/support/categories
    router.get('/categories', _getCategoriesHandler);

    // GET /api/support/priorities
    router.get('/priorities', _getPrioritiesHandler);
  }

  /// Get user's support tickets
  Future<Response> _getUserTicketsHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final queryParams = request.url.queryParameters;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;
      final offset = int.tryParse(queryParams['offset'] ?? '0') ?? 0;

      final tickets = await _supportService.getUserTickets(userId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': tickets.map((t) => t.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'offset': offset,
            'has_more': tickets.length == limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get support tickets',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Create new support ticket
  Future<Response> _createTicketHandler(Request request) async {
    try {
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      final ticket = await _supportService.createTicket(
        userId: userId,
        subject: data['subject'],
        description: data['description'],
        category: SupportCategory.fromString(data['category']),
        priority: SupportPriority.fromString(data['priority'] ?? 'normal'),
        stationId: data['stationId'],
        sessionId: data['sessionId'],
        tags: data['tags'] != null ? List<String>.from(data['tags']) : null,
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'Support ticket created successfully',
          'data': ticket.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to create support ticket',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get ticket by ID
  Future<Response> _getTicketByIdHandler(Request request) async {
    try {
      final ticketId = request.params['id']!;
      final userId = request.context['userId'] as String;

      final ticket = await _supportService.getTicketById(ticketId);

      if (ticket == null || ticket.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Support ticket not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': ticket.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get support ticket',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Update ticket
  Future<Response> _updateTicketHandler(Request request) async {
    try {
      final ticketId = request.params['id']!;
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      // Check if user owns the ticket
      final ticket = await _supportService.getTicketById(ticketId);
      if (ticket == null || ticket.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Support ticket not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      // Only allow updating certain fields for regular users
      if (data.containsKey('priority') ||
          data.containsKey('assignedTo') ||
          data.containsKey('status')) {
        return Response(
          403,
          body: jsonEncode({
            'success': false,
            'error': 'Not authorized to update this field',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      // For now, just allow updating tags
      if (data.containsKey('tags')) {
        await _supportService.addTags(
            ticketId, List<String>.from(data['tags']));
      }

      final updatedTicket = await _supportService.getTicketById(ticketId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Support ticket updated successfully',
          'data': updatedTicket?.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to update support ticket',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Close ticket
  Future<Response> _closeTicketHandler(Request request) async {
    try {
      final ticketId = request.params['id']!;
      final userId = request.context['userId'] as String;

      // Check if user owns the ticket
      final ticket = await _supportService.getTicketById(ticketId);
      if (ticket == null || ticket.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Support ticket not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      await _supportService.updateTicketStatus(ticketId, SupportStatus.closed);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Support ticket closed successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to close support ticket',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Add message to ticket
  Future<Response> _addMessageHandler(Request request) async {
    try {
      final ticketId = request.params['id']!;
      final userId = request.context['userId'] as String;
      final body = await request.readAsString();
      final data = jsonDecode(body);

      // Check if user owns the ticket
      final ticket = await _supportService.getTicketById(ticketId);
      if (ticket == null || ticket.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Support ticket not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      final message = await _supportService.addMessage(
        ticketId: ticketId,
        senderId: userId,
        senderType: 'user',
        message: data['message'],
        attachments: data['attachments'] != null
            ? List<String>.from(data['attachments'])
            : null,
        isInternal: false,
      );

      return Response(
        201,
        body: jsonEncode({
          'success': true,
          'message': 'Message added successfully',
          'data': message.toJson(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to add message',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get ticket messages
  Future<Response> _getTicketMessagesHandler(Request request) async {
    try {
      final ticketId = request.params['id']!;
      final userId = request.context['userId'] as String;

      // Check if user owns the ticket
      final ticket = await _supportService.getTicketById(ticketId);
      if (ticket == null || ticket.userId != userId) {
        return Response(
          404,
          body: jsonEncode({
            'success': false,
            'error': 'Support ticket not found',
          }),
          headers: {'content-type': 'application/json'},
        );
      }

      final messages = await _supportService.getTicketMessages(ticketId,
          includeInternal: false);

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': messages.map((m) => m.toJson()).toList(),
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get ticket messages',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Assign ticket to agent (admin only)
  Future<Response> _assignTicketHandler(Request request) async {
    try {
      final ticketId = request.params['id']!;
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final agentId = data['agentId'];

      await _supportService.assignTicket(ticketId, agentId);

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Ticket assigned successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to assign ticket',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Update ticket status (admin only)
  Future<Response> _updateTicketStatusHandler(Request request) async {
    try {
      final ticketId = request.params['id']!;
      final body = await request.readAsString();
      final data = jsonDecode(body);
      final status = SupportStatus.fromString(data['status']);
      final assignedTo = data['assignedTo'];
      final resolution = data['resolution'];

      await _supportService.updateTicketStatus(
        ticketId,
        status,
        assignedTo: assignedTo,
        resolution: resolution,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'message': 'Ticket status updated successfully',
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to update ticket status',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get all tickets (admin only)
  Future<Response> _getAllTicketsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final status = queryParams['status'] != null
          ? SupportStatus.fromString(queryParams['status']!)
          : null;
      final priority = queryParams['priority'] != null
          ? SupportPriority.fromString(queryParams['priority']!)
          : null;
      final assignedTo = queryParams['assignedTo'];
      final limit = int.tryParse(queryParams['limit'] ?? '50') ?? 50;
      final offset = int.tryParse(queryParams['offset'] ?? '0') ?? 0;

      final tickets = await _supportService.getAllTicketsAdmin(
        status: status,
        priority: priority,
        assignedTo: assignedTo,
        limit: limit,
        offset: offset,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': tickets.map((t) => t.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'offset': offset,
            'has_more': tickets.length == limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get all tickets',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Search tickets
  Future<Response> _searchTicketsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final query = queryParams['q'] ?? '';
      final status = queryParams['status'] != null
          ? SupportStatus.fromString(queryParams['status']!)
          : null;
      final category = queryParams['category'] != null
          ? SupportCategory.fromString(queryParams['category']!)
          : null;
      final limit = int.tryParse(queryParams['limit'] ?? '20') ?? 20;
      final offset = int.tryParse(queryParams['offset'] ?? '0') ?? 0;

      final tickets = await _supportService.searchTickets(
        query,
        status: status,
        category: category,
        limit: limit,
        offset: offset,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': tickets.map((t) => t.toJson()).toList(),
          'pagination': {
            'limit': limit,
            'offset': offset,
            'has_more': tickets.length == limit,
          },
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Search failed',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get support statistics (admin only)
  Future<Response> _getSupportStatsHandler(Request request) async {
    try {
      final queryParams = request.url.queryParameters;
      final startDate = queryParams['startDate'] != null
          ? DateTime.parse(queryParams['startDate']!)
          : null;
      final endDate = queryParams['endDate'] != null
          ? DateTime.parse(queryParams['endDate']!)
          : null;

      final stats = await _supportService.getTicketStats(
        startDate: startDate,
        endDate: endDate,
      );

      return Response.ok(
        jsonEncode({
          'success': true,
          'data': stats,
        }),
        headers: {'content-type': 'application/json'},
      );
    } catch (e) {
      return Response(
        500,
        body: jsonEncode({
          'success': false,
          'error': 'Failed to get support statistics',
          'message': e.toString(),
        }),
        headers: {'content-type': 'application/json'},
      );
    }
  }

  /// Get available categories
  Future<Response> _getCategoriesHandler(Request request) async {
    return Response.ok(
      jsonEncode({
        'success': true,
        'data': SupportCategory.values.map((c) => c.value).toList(),
      }),
      headers: {'content-type': 'application/json'},
    );
  }

  /// Get available priorities
  Future<Response> _getPrioritiesHandler(Request request) async {
    return Response.ok(
      jsonEncode({
        'success': true,
        'data': SupportPriority.values.map((p) => p.value).toList(),
      }),
      headers: {'content-type': 'application/json'},
    );
  }
}
