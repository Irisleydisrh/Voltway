// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'support.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupportTicket _$SupportTicketFromJson(Map<String, dynamic> json) =>
    SupportTicket(
      id: json['id'] as String,
      userId: json['userId'] as String,
      stationId: json['stationId'] as String?,
      sessionId: json['sessionId'] as String?,
      subject: json['subject'] as String,
      description: json['description'] as String,
      category: $enumDecode(_$SupportCategoryEnumMap, json['category']),
      priority: $enumDecode(_$SupportPriorityEnumMap, json['priority']),
      status: $enumDecode(_$SupportStatusEnumMap, json['status']),
      assignedTo: json['assignedTo'] as String?,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      messages: (json['messages'] as List<dynamic>?)
          ?.map((e) => SupportMessage.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      resolvedAt: json['resolvedAt'] == null
          ? null
          : DateTime.parse(json['resolvedAt'] as String),
    );

Map<String, dynamic> _$SupportTicketToJson(SupportTicket instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'stationId': instance.stationId,
      'sessionId': instance.sessionId,
      'subject': instance.subject,
      'description': instance.description,
      'category': _$SupportCategoryEnumMap[instance.category]!,
      'priority': _$SupportPriorityEnumMap[instance.priority]!,
      'status': _$SupportStatusEnumMap[instance.status]!,
      'assignedTo': instance.assignedTo,
      'tags': instance.tags,
      'messages': instance.messages,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'resolvedAt': instance.resolvedAt?.toIso8601String(),
    };

const _$SupportCategoryEnumMap = {
  SupportCategory.technicalIssue: 'technicalIssue',
  SupportCategory.billing: 'billing',
  SupportCategory.stationProblem: 'stationProblem',
  SupportCategory.accountIssue: 'accountIssue',
  SupportCategory.featureRequest: 'featureRequest',
  SupportCategory.generalInquiry: 'generalInquiry',
  SupportCategory.emergency: 'emergency',
};

const _$SupportPriorityEnumMap = {
  SupportPriority.low: 'low',
  SupportPriority.medium: 'medium',
  SupportPriority.high: 'high',
  SupportPriority.urgent: 'urgent',
};

const _$SupportStatusEnumMap = {
  SupportStatus.open: 'open',
  SupportStatus.pending: 'pending',
  SupportStatus.inProgress: 'inProgress',
  SupportStatus.resolved: 'resolved',
  SupportStatus.closed: 'closed',
};

SupportMessage _$SupportMessageFromJson(Map<String, dynamic> json) =>
    SupportMessage(
      id: json['id'] as String,
      ticketId: json['ticketId'] as String,
      senderId: json['senderId'] as String,
      senderType: json['senderType'] as String,
      message: json['message'] as String,
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      isInternal: json['isInternal'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$SupportMessageToJson(SupportMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'ticketId': instance.ticketId,
      'senderId': instance.senderId,
      'senderType': instance.senderType,
      'message': instance.message,
      'attachments': instance.attachments,
      'isInternal': instance.isInternal,
      'createdAt': instance.createdAt.toIso8601String(),
    };

CreateSupportTicketRequest _$CreateSupportTicketRequestFromJson(
        Map<String, dynamic> json) =>
    CreateSupportTicketRequest(
      stationId: json['stationId'] as String?,
      sessionId: json['sessionId'] as String?,
      subject: json['subject'] as String,
      description: json['description'] as String,
      category: $enumDecode(_$SupportCategoryEnumMap, json['category']),
      priority:
          $enumDecodeNullable(_$SupportPriorityEnumMap, json['priority']) ??
              SupportPriority.medium,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
    );

Map<String, dynamic> _$CreateSupportTicketRequestToJson(
        CreateSupportTicketRequest instance) =>
    <String, dynamic>{
      'stationId': instance.stationId,
      'sessionId': instance.sessionId,
      'subject': instance.subject,
      'description': instance.description,
      'category': _$SupportCategoryEnumMap[instance.category]!,
      'priority': _$SupportPriorityEnumMap[instance.priority]!,
      'tags': instance.tags,
    };
