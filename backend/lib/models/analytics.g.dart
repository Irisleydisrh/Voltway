// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analytics.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StationAnalytics _$StationAnalyticsFromJson(Map<String, dynamic> json) =>
    StationAnalytics(
      stationId: json['stationId'] as String,
      date: DateTime.parse(json['date'] as String),
      totalSessions: (json['totalSessions'] as num).toInt(),
      totalEnergy: (json['totalEnergy'] as num).toDouble(),
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalUsers: (json['totalUsers'] as num).toInt(),
      averageSessionDuration:
          (json['averageSessionDuration'] as num).toDouble(),
      averageEnergyPerSession:
          (json['averageEnergyPerSession'] as num).toDouble(),
      connectorUsage: Map<String, int>.from(json['connectorUsage'] as Map),
      revenueByConnector:
          (json['revenueByConnector'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      peakHour: (json['peakHour'] as num).toInt(),
      uptimePercentage: (json['uptimePercentage'] as num).toDouble(),
      totalReservations: (json['totalReservations'] as num).toInt(),
      cancelledReservations: (json['cancelledReservations'] as num).toInt(),
      cancellationRate: (json['cancellationRate'] as num).toDouble(),
    );

Map<String, dynamic> _$StationAnalyticsToJson(StationAnalytics instance) =>
    <String, dynamic>{
      'stationId': instance.stationId,
      'date': instance.date.toIso8601String(),
      'totalSessions': instance.totalSessions,
      'totalEnergy': instance.totalEnergy,
      'totalRevenue': instance.totalRevenue,
      'totalUsers': instance.totalUsers,
      'averageSessionDuration': instance.averageSessionDuration,
      'averageEnergyPerSession': instance.averageEnergyPerSession,
      'connectorUsage': instance.connectorUsage,
      'revenueByConnector': instance.revenueByConnector,
      'peakHour': instance.peakHour,
      'uptimePercentage': instance.uptimePercentage,
      'totalReservations': instance.totalReservations,
      'cancelledReservations': instance.cancelledReservations,
      'cancellationRate': instance.cancellationRate,
    };

UserAnalytics _$UserAnalyticsFromJson(Map<String, dynamic> json) =>
    UserAnalytics(
      userId: json['userId'] as String,
      date: DateTime.parse(json['date'] as String),
      totalSessions: (json['totalSessions'] as num).toInt(),
      totalEnergy: (json['totalEnergy'] as num).toDouble(),
      totalSpent: (json['totalSpent'] as num).toDouble(),
      averageSessionCost: (json['averageSessionCost'] as num).toDouble(),
      averageEnergyPerSession:
          (json['averageEnergyPerSession'] as num).toDouble(),
      totalReservations: (json['totalReservations'] as num).toInt(),
      cancelledReservations: (json['cancelledReservations'] as num).toInt(),
      cancellationRate: (json['cancellationRate'] as num).toDouble(),
      stationVisits: Map<String, int>.from(json['stationVisits'] as Map),
      spendingByStation:
          (json['spendingByStation'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      favoriteConnectorType: (json['favoriteConnectorType'] as num).toInt(),
      averageRating: (json['averageRating'] as num).toDouble(),
      totalReviews: (json['totalReviews'] as num).toInt(),
    );

Map<String, dynamic> _$UserAnalyticsToJson(UserAnalytics instance) =>
    <String, dynamic>{
      'userId': instance.userId,
      'date': instance.date.toIso8601String(),
      'totalSessions': instance.totalSessions,
      'totalEnergy': instance.totalEnergy,
      'totalSpent': instance.totalSpent,
      'averageSessionCost': instance.averageSessionCost,
      'averageEnergyPerSession': instance.averageEnergyPerSession,
      'totalReservations': instance.totalReservations,
      'cancelledReservations': instance.cancelledReservations,
      'cancellationRate': instance.cancellationRate,
      'stationVisits': instance.stationVisits,
      'spendingByStation': instance.spendingByStation,
      'favoriteConnectorType': instance.favoriteConnectorType,
      'averageRating': instance.averageRating,
      'totalReviews': instance.totalReviews,
    };

SystemAnalytics _$SystemAnalyticsFromJson(Map<String, dynamic> json) =>
    SystemAnalytics(
      date: DateTime.parse(json['date'] as String),
      totalUsers: (json['totalUsers'] as num).toInt(),
      activeUsers: (json['activeUsers'] as num).toInt(),
      totalStations: (json['totalStations'] as num).toInt(),
      activeStations: (json['activeStations'] as num).toInt(),
      totalSessions: (json['totalSessions'] as num).toInt(),
      totalEnergy: (json['totalEnergy'] as num).toDouble(),
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      totalReservations: (json['totalReservations'] as num).toInt(),
      averageSessionDuration:
          (json['averageSessionDuration'] as num).toDouble(),
      averageRevenuePerUser: (json['averageRevenuePerUser'] as num).toDouble(),
      sessionsByHour: Map<String, int>.from(json['sessionsByHour'] as Map),
      revenueByPaymentMethod:
          (json['revenueByPaymentMethod'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      usersByRegion: Map<String, int>.from(json['usersByRegion'] as Map),
      systemUptime: (json['systemUptime'] as num).toDouble(),
      totalSupportTickets: (json['totalSupportTickets'] as num).toInt(),
      resolvedSupportTickets: (json['resolvedSupportTickets'] as num).toInt(),
    );

Map<String, dynamic> _$SystemAnalyticsToJson(SystemAnalytics instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'totalUsers': instance.totalUsers,
      'activeUsers': instance.activeUsers,
      'totalStations': instance.totalStations,
      'activeStations': instance.activeStations,
      'totalSessions': instance.totalSessions,
      'totalEnergy': instance.totalEnergy,
      'totalRevenue': instance.totalRevenue,
      'totalReservations': instance.totalReservations,
      'averageSessionDuration': instance.averageSessionDuration,
      'averageRevenuePerUser': instance.averageRevenuePerUser,
      'sessionsByHour': instance.sessionsByHour,
      'revenueByPaymentMethod': instance.revenueByPaymentMethod,
      'usersByRegion': instance.usersByRegion,
      'systemUptime': instance.systemUptime,
      'totalSupportTickets': instance.totalSupportTickets,
      'resolvedSupportTickets': instance.resolvedSupportTickets,
    };

ChargingSessionAnalytics _$ChargingSessionAnalyticsFromJson(
        Map<String, dynamic> json) =>
    ChargingSessionAnalytics(
      sessionId: json['sessionId'] as String,
      userId: json['userId'] as String,
      stationId: json['stationId'] as String,
      connectorId: json['connectorId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] == null
          ? null
          : DateTime.parse(json['endTime'] as String),
      energyConsumed: (json['energyConsumed'] as num).toDouble(),
      cost: (json['cost'] as num).toDouble(),
      efficiency: (json['efficiency'] as num).toDouble(),
      environmentalData: json['environmentalData'] as Map<String, dynamic>,
      performanceMetrics: json['performanceMetrics'] as Map<String, dynamic>,
    );

Map<String, dynamic> _$ChargingSessionAnalyticsToJson(
        ChargingSessionAnalytics instance) =>
    <String, dynamic>{
      'sessionId': instance.sessionId,
      'userId': instance.userId,
      'stationId': instance.stationId,
      'connectorId': instance.connectorId,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime?.toIso8601String(),
      'energyConsumed': instance.energyConsumed,
      'cost': instance.cost,
      'efficiency': instance.efficiency,
      'environmentalData': instance.environmentalData,
      'performanceMetrics': instance.performanceMetrics,
    };

RevenueAnalytics _$RevenueAnalyticsFromJson(Map<String, dynamic> json) =>
    RevenueAnalytics(
      period: DateTime.parse(json['period'] as String),
      periodType: json['periodType'] as String,
      totalRevenue: (json['totalRevenue'] as num).toDouble(),
      sessionRevenue: (json['sessionRevenue'] as num).toDouble(),
      reservationRevenue: (json['reservationRevenue'] as num).toDouble(),
      subscriptionRevenue: (json['subscriptionRevenue'] as num).toDouble(),
      revenueByStation: (json['revenueByStation'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      revenueByPaymentMethod:
          (json['revenueByPaymentMethod'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      revenueByUserType:
          (json['revenueByUserType'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      averageTransactionValue:
          (json['averageTransactionValue'] as num).toDouble(),
      totalTransactions: (json['totalTransactions'] as num).toInt(),
      refundAmount: (json['refundAmount'] as num).toDouble(),
      refundCount: (json['refundCount'] as num).toInt(),
    );

Map<String, dynamic> _$RevenueAnalyticsToJson(RevenueAnalytics instance) =>
    <String, dynamic>{
      'period': instance.period.toIso8601String(),
      'periodType': instance.periodType,
      'totalRevenue': instance.totalRevenue,
      'sessionRevenue': instance.sessionRevenue,
      'reservationRevenue': instance.reservationRevenue,
      'subscriptionRevenue': instance.subscriptionRevenue,
      'revenueByStation': instance.revenueByStation,
      'revenueByPaymentMethod': instance.revenueByPaymentMethod,
      'revenueByUserType': instance.revenueByUserType,
      'averageTransactionValue': instance.averageTransactionValue,
      'totalTransactions': instance.totalTransactions,
      'refundAmount': instance.refundAmount,
      'refundCount': instance.refundCount,
    };

AnalyticsQuery _$AnalyticsQueryFromJson(Map<String, dynamic> json) =>
    AnalyticsQuery(
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      period: $enumDecode(_$AnalyticsPeriodEnumMap, json['period']),
      stationIds: (json['stationIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      userIds:
          (json['userIds'] as List<dynamic>?)?.map((e) => e as String).toList(),
      region: json['region'] as String?,
    );

Map<String, dynamic> _$AnalyticsQueryToJson(AnalyticsQuery instance) =>
    <String, dynamic>{
      'startDate': instance.startDate.toIso8601String(),
      'endDate': instance.endDate.toIso8601String(),
      'period': _$AnalyticsPeriodEnumMap[instance.period]!,
      'stationIds': instance.stationIds,
      'userIds': instance.userIds,
      'region': instance.region,
    };

const _$AnalyticsPeriodEnumMap = {
  AnalyticsPeriod.daily: 'daily',
  AnalyticsPeriod.weekly: 'weekly',
  AnalyticsPeriod.monthly: 'monthly',
  AnalyticsPeriod.yearly: 'yearly',
};
