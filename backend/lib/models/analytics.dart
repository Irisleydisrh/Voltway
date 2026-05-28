import 'package:json_annotation/json_annotation.dart';

part 'analytics.g.dart';

@JsonSerializable()
class StationAnalytics {
  final String stationId;
  final DateTime date;
  final int totalSessions;
  final double totalEnergy;
  final double totalRevenue;
  final int totalUsers;
  final double averageSessionDuration;
  final double averageEnergyPerSession;
  final Map<String, int> connectorUsage;
  final Map<String, double> revenueByConnector;
  final int peakHour;
  final double uptimePercentage;
  final int totalReservations;
  final int cancelledReservations;
  final double cancellationRate;

  StationAnalytics({
    required this.stationId,
    required this.date,
    required this.totalSessions,
    required this.totalEnergy,
    required this.totalRevenue,
    required this.totalUsers,
    required this.averageSessionDuration,
    required this.averageEnergyPerSession,
    required this.connectorUsage,
    required this.revenueByConnector,
    required this.peakHour,
    required this.uptimePercentage,
    required this.totalReservations,
    required this.cancelledReservations,
    required this.cancellationRate,
  });

  factory StationAnalytics.fromJson(Map<String, dynamic> json) =>
      _$StationAnalyticsFromJson(json);
  Map<String, dynamic> toJson() => _$StationAnalyticsToJson(this);
}

@JsonSerializable()
class UserAnalytics {
  final String userId;
  final DateTime date;
  final int totalSessions;
  final double totalEnergy;
  final double totalSpent;
  final double averageSessionCost;
  final double averageEnergyPerSession;
  final int totalReservations;
  final int cancelledReservations;
  final double cancellationRate;
  final Map<String, int> stationVisits;
  final Map<String, double> spendingByStation;
  final int favoriteConnectorType;
  final double averageRating;
  final int totalReviews;

  UserAnalytics({
    required this.userId,
    required this.date,
    required this.totalSessions,
    required this.totalEnergy,
    required this.totalSpent,
    required this.averageSessionCost,
    required this.averageEnergyPerSession,
    required this.totalReservations,
    required this.cancelledReservations,
    required this.cancellationRate,
    required this.stationVisits,
    required this.spendingByStation,
    required this.favoriteConnectorType,
    required this.averageRating,
    required this.totalReviews,
  });

  factory UserAnalytics.fromJson(Map<String, dynamic> json) =>
      _$UserAnalyticsFromJson(json);
  Map<String, dynamic> toJson() => _$UserAnalyticsToJson(this);
}

@JsonSerializable()
class SystemAnalytics {
  final DateTime date;
  final int totalUsers;
  final int activeUsers;
  final int totalStations;
  final int activeStations;
  final int totalSessions;
  final double totalEnergy;
  final double totalRevenue;
  final int totalReservations;
  final double averageSessionDuration;
  final double averageRevenuePerUser;
  final Map<String, int> sessionsByHour;
  final Map<String, double> revenueByPaymentMethod;
  final Map<String, int> usersByRegion;
  final double systemUptime;
  final int totalSupportTickets;
  final int resolvedSupportTickets;

  SystemAnalytics({
    required this.date,
    required this.totalUsers,
    required this.activeUsers,
    required this.totalStations,
    required this.activeStations,
    required this.totalSessions,
    required this.totalEnergy,
    required this.totalRevenue,
    required this.totalReservations,
    required this.averageSessionDuration,
    required this.averageRevenuePerUser,
    required this.sessionsByHour,
    required this.revenueByPaymentMethod,
    required this.usersByRegion,
    required this.systemUptime,
    required this.totalSupportTickets,
    required this.resolvedSupportTickets,
  });

  factory SystemAnalytics.fromJson(Map<String, dynamic> json) =>
      _$SystemAnalyticsFromJson(json);
  Map<String, dynamic> toJson() => _$SystemAnalyticsToJson(this);
}

@JsonSerializable()
class ChargingSessionAnalytics {
  final String sessionId;
  final String userId;
  final String stationId;
  final String connectorId;
  final DateTime startTime;
  final DateTime? endTime;
  final double energyConsumed;
  final double cost;
  final double efficiency;
  final Map<String, dynamic> environmentalData;
  final Map<String, dynamic> performanceMetrics;

  ChargingSessionAnalytics({
    required this.sessionId,
    required this.userId,
    required this.stationId,
    required this.connectorId,
    required this.startTime,
    this.endTime,
    required this.energyConsumed,
    required this.cost,
    required this.efficiency,
    required this.environmentalData,
    required this.performanceMetrics,
  });

  factory ChargingSessionAnalytics.fromJson(Map<String, dynamic> json) =>
      _$ChargingSessionAnalyticsFromJson(json);
  Map<String, dynamic> toJson() => _$ChargingSessionAnalyticsToJson(this);

  Duration? get duration => endTime?.difference(startTime);
  double get costPerKwh => energyConsumed > 0 ? cost / energyConsumed : 0;
}

@JsonSerializable()
class RevenueAnalytics {
  final DateTime period;
  final String periodType; // 'daily', 'weekly', 'monthly', 'yearly'
  final double totalRevenue;
  final double sessionRevenue;
  final double reservationRevenue;
  final double subscriptionRevenue;
  final Map<String, double> revenueByStation;
  final Map<String, double> revenueByPaymentMethod;
  final Map<String, double> revenueByUserType;
  final double averageTransactionValue;
  final int totalTransactions;
  final double refundAmount;
  final int refundCount;

  RevenueAnalytics({
    required this.period,
    required this.periodType,
    required this.totalRevenue,
    required this.sessionRevenue,
    required this.reservationRevenue,
    required this.subscriptionRevenue,
    required this.revenueByStation,
    required this.revenueByPaymentMethod,
    required this.revenueByUserType,
    required this.averageTransactionValue,
    required this.totalTransactions,
    required this.refundAmount,
    required this.refundCount,
  });

  factory RevenueAnalytics.fromJson(Map<String, dynamic> json) =>
      _$RevenueAnalyticsFromJson(json);
  Map<String, dynamic> toJson() => _$RevenueAnalyticsToJson(this);

  double get netRevenue => totalRevenue - refundAmount;
  double get refundRate =>
      totalTransactions > 0 ? refundCount / totalTransactions : 0;
}

enum AnalyticsPeriod {
  daily,
  weekly,
  monthly,
  yearly;

  String get value {
    switch (this) {
      case AnalyticsPeriod.daily:
        return 'daily';
      case AnalyticsPeriod.weekly:
        return 'weekly';
      case AnalyticsPeriod.monthly:
        return 'monthly';
      case AnalyticsPeriod.yearly:
        return 'yearly';
    }
  }

  static AnalyticsPeriod fromString(String value) {
    switch (value) {
      case 'daily':
        return AnalyticsPeriod.daily;
      case 'weekly':
        return AnalyticsPeriod.weekly;
      case 'monthly':
        return AnalyticsPeriod.monthly;
      case 'yearly':
        return AnalyticsPeriod.yearly;
      default:
        throw ArgumentError('Invalid analytics period: $value');
    }
  }
}

@JsonSerializable()
class AnalyticsQuery {
  final DateTime startDate;
  final DateTime endDate;
  final AnalyticsPeriod period;
  final List<String>? stationIds;
  final List<String>? userIds;
  final String? region;

  AnalyticsQuery({
    required this.startDate,
    required this.endDate,
    required this.period,
    this.stationIds,
    this.userIds,
    this.region,
  });

  factory AnalyticsQuery.fromJson(Map<String, dynamic> json) =>
      _$AnalyticsQueryFromJson(json);
  Map<String, dynamic> toJson() => _$AnalyticsQueryToJson(this);
}
