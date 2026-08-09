import 'cargo_listing_model.dart';
import 'driver_vehicle_model.dart';

/// A driver currently advertising themselves as available, shown on a
/// shipper's Home dashboard ("Bugun ketayotgan haydovchilar").
class NearbyDriverModel {
  final String id;
  final String? fullName;
  final String? phone;
  final double? ratingAvg;
  final int ratingCount;
  final DriverVehicleModel vehicle;
  final GeoPoint? dropoff;
  final String? departsAt;
  final double distanceKm;
  final bool recommended;

  const NearbyDriverModel({
    required this.id,
    this.fullName,
    this.phone,
    this.ratingAvg,
    this.ratingCount = 0,
    required this.vehicle,
    this.dropoff,
    this.departsAt,
    required this.distanceKm,
    this.recommended = false,
  });

  factory NearbyDriverModel.fromJson(Map<String, dynamic> json) {
    final vehicleJson = json['vehicle'] as Map<String, dynamic>? ?? const {};
    return NearbyDriverModel(
      id: json['id'].toString(),
      fullName: json['fullName'] as String?,
      phone: json['phone'] as String?,
      ratingAvg: (json['ratingAvg'] as num?)?.toDouble(),
      ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
      vehicle: DriverVehicleModel(
        brandModel: vehicleJson['brandModel'] as String? ?? '',
        color: vehicleJson['color'] as String? ?? '',
        plateNumber: '',
        sizeLabel: vehicleJson['sizeLabel'] as String? ?? '',
        capacityTons: (vehicleJson['capacityTons'] as num?)?.toDouble(),
      ),
      dropoff: json['dropoff'] != null
          ? GeoPoint.fromJson(json['dropoff'] as Map<String, dynamic>)
          : null,
      departsAt: json['departsAt'] as String?,
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      recommended: json['recommended'] as bool? ?? false,
    );
  }
}

/// A route's recent activity summary ("Yo'nalishlar statistikasi").
class TrendingRouteModel {
  final String pickupLabel;
  final String dropoffLabel;
  final int cargoCount;
  final int driverCount;
  final double? avgPrice;

  const TrendingRouteModel({
    required this.pickupLabel,
    required this.dropoffLabel,
    required this.cargoCount,
    required this.driverCount,
    this.avgPrice,
  });

  factory TrendingRouteModel.fromJson(Map<String, dynamic> json) {
    return TrendingRouteModel(
      pickupLabel: json['pickupLabel'] as String,
      dropoffLabel: json['dropoffLabel'] as String,
      cargoCount: (json['cargoCount'] as num?)?.toInt() ?? 0,
      driverCount: (json['driverCount'] as num?)?.toInt() ?? 0,
      avgPrice: (json['avgPrice'] as num?)?.toDouble(),
    );
  }
}

/// One day's average price, a point on the price-trend chart.
class PricePoint {
  final DateTime date;
  final double? avgPrice;

  const PricePoint({required this.date, this.avgPrice});

  factory PricePoint.fromJson(Map<String, dynamic> json) {
    return PricePoint(
      date: DateTime.parse(json['date'] as String),
      avgPrice: (json['avgPrice'] as num?)?.toDouble(),
    );
  }
}

/// Market price summary for a single route ("Narxlar qanday?").
class PriceAnalyticsModel {
  final String pickupLabel;
  final String dropoffLabel;
  final double? avgPrice;
  final double? minPrice;
  final double? maxPrice;
  final List<PricePoint> weeklyTrend;

  const PriceAnalyticsModel({
    required this.pickupLabel,
    required this.dropoffLabel,
    this.avgPrice,
    this.minPrice,
    this.maxPrice,
    this.weeklyTrend = const [],
  });

  factory PriceAnalyticsModel.fromJson(Map<String, dynamic> json) {
    return PriceAnalyticsModel(
      pickupLabel: json['pickupLabel'] as String,
      dropoffLabel: json['dropoffLabel'] as String,
      avgPrice: (json['avgPrice'] as num?)?.toDouble(),
      minPrice: (json['minPrice'] as num?)?.toDouble(),
      maxPrice: (json['maxPrice'] as num?)?.toDouble(),
      weeklyTrend: (json['weeklyTrend'] as List<dynamic>? ?? const [])
          .map((e) => PricePoint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// This calendar month's completed activity — a driver's earnings from
/// deliveries they completed, or a shipper's spend on shipments that
/// actually went through (see backend dashboardService.getMonthlyStats;
/// role-branched server-side, same [count]/[total] shape either way).
class MonthlyStatsModel {
  final int count;
  final double total;

  const MonthlyStatsModel({this.count = 0, this.total = 0});

  factory MonthlyStatsModel.fromJson(Map<String, dynamic> json) {
    return MonthlyStatsModel(
      count: (json['count'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toDouble() ?? 0,
    );
  }
}

/// Unread counts for the Home header's bell/chat icons.
class DashboardBadges {
  final int unreadNotifications;
  final int unreadMessages;

  const DashboardBadges({
    this.unreadNotifications = 0,
    this.unreadMessages = 0,
  });

  factory DashboardBadges.fromJson(Map<String, dynamic> json) {
    return DashboardBadges(
      unreadNotifications: (json['unreadNotifications'] as num?)?.toInt() ?? 0,
      unreadMessages: (json['unreadMessages'] as num?)?.toInt() ?? 0,
    );
  }
}

/// One aggregated response from `GET /api/dashboard/home`, role-branched
/// server-side: a shipper gets [nearbyDrivers] populated, a driver gets
/// [nearbyCargo]/[urgentCargo] instead.
class DashboardHomeModel {
  final DashboardBadges badges;
  final List<NearbyDriverModel> nearbyDrivers;
  final List<CargoListingModel> nearbyCargo;
  final List<CargoListingModel> urgentCargo;
  final List<TrendingRouteModel> trendingRoutes;
  final PriceAnalyticsModel? priceAnalytics;
  final MonthlyStatsModel monthlyStats;

  const DashboardHomeModel({
    required this.badges,
    this.nearbyDrivers = const [],
    this.nearbyCargo = const [],
    this.urgentCargo = const [],
    this.trendingRoutes = const [],
    this.priceAnalytics,
    this.monthlyStats = const MonthlyStatsModel(),
  });

  factory DashboardHomeModel.fromJson(Map<String, dynamic> json) {
    return DashboardHomeModel(
      badges: DashboardBadges.fromJson(
        json['badges'] as Map<String, dynamic>? ?? const {},
      ),
      nearbyDrivers: (json['nearbyDrivers'] as List<dynamic>? ?? const [])
          .map((e) => NearbyDriverModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      nearbyCargo: (json['nearbyCargo'] as List<dynamic>? ?? const [])
          .map((e) => CargoListingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      urgentCargo: (json['urgentCargo'] as List<dynamic>? ?? const [])
          .map((e) => CargoListingModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      trendingRoutes: (json['trendingRoutes'] as List<dynamic>? ?? const [])
          .map((e) => TrendingRouteModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      priceAnalytics: json['priceAnalytics'] != null
          ? PriceAnalyticsModel.fromJson(
              json['priceAnalytics'] as Map<String, dynamic>,
            )
          : null,
      monthlyStats: json['monthlyStats'] != null
          ? MonthlyStatsModel.fromJson(json['monthlyStats'] as Map<String, dynamic>)
          : const MonthlyStatsModel(),
    );
  }
}

/// One entry in the notification bell's list (`GET /api/notifications`).
class NotificationModel {
  final String id;
  final String type;
  final String title;
  final String? body;
  final String createdAt;

  const NotificationModel({
    required this.id,
    required this.type,
    required this.title,
    this.body,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'].toString(),
      type: json['type'] as String,
      title: json['title'] as String,
      body: json['body'] as String?,
      createdAt: json['createdAt'] as String,
    );
  }
}
