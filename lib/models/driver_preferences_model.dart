/// A driver's dispatch-behavior preferences — what work ALIGO should
/// bring them — kept separate from [DriverVehicleModel]'s capability data
/// (what their truck *is*), since this is set from its own settings
/// screen, not onboarding. See `GET/PUT /api/profile/preferences`.
class DriverPreferencesModel {
  final bool autoOffersEnabled;
  final double? minPrice;
  final double? maxDistanceKm;
  final List<String> preferredRegions;
  final List<String> preferredCargoTypes;
  final String? workingHoursStart;
  final String? workingHoursEnd;

  const DriverPreferencesModel({
    this.autoOffersEnabled = true,
    this.minPrice,
    this.maxDistanceKm,
    this.preferredRegions = const [],
    this.preferredCargoTypes = const [],
    this.workingHoursStart,
    this.workingHoursEnd,
  });

  factory DriverPreferencesModel.fromJson(Map<String, dynamic> json) {
    return DriverPreferencesModel(
      autoOffersEnabled: json['autoOffersEnabled'] as bool? ?? true,
      minPrice: (json['minPrice'] as num?)?.toDouble(),
      maxDistanceKm: (json['maxDistanceKm'] as num?)?.toDouble(),
      preferredRegions: (json['preferredRegions'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      preferredCargoTypes: (json['preferredCargoTypes'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      workingHoursStart: json['workingHoursStart'] as String?,
      workingHoursEnd: json['workingHoursEnd'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'autoOffersEnabled': autoOffersEnabled,
    'minPrice': minPrice,
    'maxDistanceKm': maxDistanceKm,
    'preferredRegions': preferredRegions,
    'preferredCargoTypes': preferredCargoTypes,
    'workingHoursStart': workingHoursStart,
    'workingHoursEnd': workingHoursEnd,
  };

  DriverPreferencesModel copyWith({
    bool? autoOffersEnabled,
    double? minPrice,
    bool clearMinPrice = false,
    double? maxDistanceKm,
    bool clearMaxDistanceKm = false,
    List<String>? preferredRegions,
    List<String>? preferredCargoTypes,
    String? workingHoursStart,
    String? workingHoursEnd,
  }) {
    return DriverPreferencesModel(
      autoOffersEnabled: autoOffersEnabled ?? this.autoOffersEnabled,
      minPrice: clearMinPrice ? null : (minPrice ?? this.minPrice),
      maxDistanceKm: clearMaxDistanceKm ? null : (maxDistanceKm ?? this.maxDistanceKm),
      preferredRegions: preferredRegions ?? this.preferredRegions,
      preferredCargoTypes: preferredCargoTypes ?? this.preferredCargoTypes,
      workingHoursStart: workingHoursStart ?? this.workingHoursStart,
      workingHoursEnd: workingHoursEnd ?? this.workingHoursEnd,
    );
  }
}
