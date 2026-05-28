import 'package:json_annotation/json_annotation.dart';

part 'support.g.dart';

@JsonSerializable()
class SupportTicket {
  final String id;
  final String userId;
  final String? stationId;
  final String? sessionId;
  final String subject;
  final String description;
  final SupportCategory category;
  final SupportPriority priority;
  final SupportStatus status;
  final String? assignedTo;
  final List<String> tags;
  final List<SupportMessage> messages;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;

  SupportTicket({
    required this.id,
    required this.userId,
    this.stationId,
    this.sessionId,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    this.assignedTo,
    List<String>? tags,
    List<SupportMessage>? messages,
    required this.createdAt,
    required this.updatedAt,
    this.resolvedAt,
  })  : tags = tags ?? [],
        messages = messages ?? [];

  factory SupportTicket.fromJson(Map<String, dynamic> json) =>
      _$SupportTicketFromJson(json);
  Map<String, dynamic> toJson() => _$SupportTicketToJson(this);

  bool get isOpen => status == SupportStatus.open;
  bool get isPending => status == SupportStatus.pending;
  bool get isResolved => status == SupportStatus.resolved;
  bool get isClosed => status == SupportStatus.closed;

  Duration? get resolutionTime => resolvedAt?.difference(createdAt);
}

@JsonSerializable()
class SupportMessage {
  final String id;
  final String ticketId;
  final String senderId;
  final String senderType; // 'user' or 'support'
  final String message;
  final List<String>? attachments;
  final bool isInternal;
  final DateTime createdAt;

  SupportMessage({
    required this.id,
    required this.ticketId,
    required this.senderId,
    required this.senderType,
    required this.message,
    this.attachments,
    this.isInternal = false,
    required this.createdAt,
  });

  factory SupportMessage.fromJson(Map<String, dynamic> json) =>
      _$SupportMessageFromJson(json);
  Map<String, dynamic> toJson() => _$SupportMessageToJson(this);
}

enum SupportCategory {
  technicalIssue,
  billing,
  stationProblem,
  accountIssue,
  featureRequest,
  generalInquiry,
  emergency;

  String get value {
    switch (this) {
      case SupportCategory.technicalIssue:
        return 'technical_issue';
      case SupportCategory.billing:
        return 'billing';
      case SupportCategory.stationProblem:
        return 'station_problem';
      case SupportCategory.accountIssue:
        return 'account_issue';
      case SupportCategory.featureRequest:
        return 'feature_request';
      case SupportCategory.generalInquiry:
        return 'general_inquiry';
      case SupportCategory.emergency:
        return 'emergency';
    }
  }

  static SupportCategory fromString(String value) {
    switch (value) {
      case 'technical_issue':
        return SupportCategory.technicalIssue;
      case 'billing':
        return SupportCategory.billing;
      case 'station_problem':
        return SupportCategory.stationProblem;
      case 'account_issue':
        return SupportCategory.accountIssue;
      case 'feature_request':
        return SupportCategory.featureRequest;
      case 'general_inquiry':
        return SupportCategory.generalInquiry;
      case 'emergency':
        return SupportCategory.emergency;
      default:
        return SupportCategory.generalInquiry;
    }
  }
}

enum SupportPriority {
  low,
  medium,
  high,
  urgent;

  String get value {
    switch (this) {
      case SupportPriority.low:
        return 'low';
      case SupportPriority.medium:
        return 'medium';
      case SupportPriority.high:
        return 'high';
      case SupportPriority.urgent:
        return 'urgent';
    }
  }

  static SupportPriority fromString(String value) {
    switch (value) {
      case 'low':
        return SupportPriority.low;
      case 'medium':
        return SupportPriority.medium;
      case 'high':
        return SupportPriority.high;
      case 'urgent':
        return SupportPriority.urgent;
      default:
        return SupportPriority.medium;
    }
  }
}

enum SupportStatus {
  open,
  pending,
  inProgress,
  resolved,
  closed;

  String get value {
    switch (this) {
      case SupportStatus.open:
        return 'open';
      case SupportStatus.pending:
        return 'pending';
      case SupportStatus.inProgress:
        return 'in_progress';
      case SupportStatus.resolved:
        return 'resolved';
      case SupportStatus.closed:
        return 'closed';
    }
  }

  static SupportStatus fromString(String value) {
    switch (value) {
      case 'open':
        return SupportStatus.open;
      case 'pending':
        return SupportStatus.pending;
      case 'in_progress':
        return SupportStatus.inProgress;
      case 'resolved':
        return SupportStatus.resolved;
      case 'closed':
        return SupportStatus.closed;
      default:
        return SupportStatus.open;
    }
  }
}

@JsonSerializable()
class CreateSupportTicketRequest {
  final String? stationId;
  final String? sessionId;
  final String subject;
  final String description;
  final SupportCategory category;
  final SupportPriority priority;
  final List<String>? tags;

  CreateSupportTicketRequest({
    this.stationId,
    this.sessionId,
    required this.subject,
    required this.description,
    required this.category,
    this.priority = SupportPriority.medium,
    this.tags,
  });

  factory CreateSupportTicketRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateSupportTicketRequestFromJson(json);
  Map<String, dynamic> toJson() => _$CreateSupportTicketRequestToJson(this);
}
