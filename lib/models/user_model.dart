import 'cargo_listing_model.dart' show GeoPoint;
import 'driver_vehicle_model.dart';

/// Which side of the marketplace an Aligo user operates on.
enum UserRole {
  driver,
  shipper;

  String get apiValue => name;

  static UserRole? fromApiValue(String? value) {
    for (final role in UserRole.values) {
      if (role.apiValue == value) return role;
    }
    return null;
  }
}

/// Represents an authenticated Aligo customer or driver.
class UserModel {
  final String id;
  final String? fullName;
  final String? phoneNumber;
  final String? email;
  final String? avatarUrl;
  final bool isVerified;
  final UserRole? role;
  final String? address;
  final int? age;
  final double? lat;
  final double? lng;
  final bool isAvailable;
  final GeoPoint? availableDropoff;
  final String? availableDepartsAt;
  // Where onboarding currently stands — 'role_required' | 'profile_required'
  // | 'vehicle_required' | 'completed' (see backend onboardingService.js).
  // Null only means an older response that predates this field; treated as
  // complete so it never traps an otherwise-normal session.
  final String? onboardingStatus;
  final List<String> missingFields;
  // The driver's registered vehicle, when role == driver and one exists —
  // lets the profile edit/resume form prefill it instead of asking the
  // driver to re-type a truck they already registered.
  final DriverVehicleModel? vehicle;
  // Whether the account already has a password set (see
  // passwordService.js) — false for a Google-only account that never
  // set one. Drives whether ProfileScreen offers "Change password" or
  // "Set a password".
  final bool hasPassword;

  const UserModel({
    required this.id,
    this.fullName,
    this.phoneNumber,
    this.email,
    this.avatarUrl,
    this.isVerified = false,
    this.role,
    this.address,
    this.age,
    this.lat,
    this.lng,
    this.isAvailable = false,
    this.availableDropoff,
    this.availableDepartsAt,
    this.onboardingStatus,
    this.missingFields = const [],
    this.vehicle,
    this.hasPassword = false,
  });

  bool get onboardingComplete =>
      onboardingStatus == null || onboardingStatus == 'completed';

  UserModel copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? email,
    String? avatarUrl,
    bool? isVerified,
    UserRole? role,
    String? address,
    int? age,
    double? lat,
    double? lng,
    bool? isAvailable,
    GeoPoint? availableDropoff,
    String? availableDepartsAt,
    String? onboardingStatus,
    List<String>? missingFields,
    DriverVehicleModel? vehicle,
    bool? hasPassword,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isVerified: isVerified ?? this.isVerified,
      role: role ?? this.role,
      address: address ?? this.address,
      age: age ?? this.age,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isAvailable: isAvailable ?? this.isAvailable,
      availableDropoff: availableDropoff ?? this.availableDropoff,
      availableDepartsAt: availableDepartsAt ?? this.availableDepartsAt,
      onboardingStatus: onboardingStatus ?? this.onboardingStatus,
      missingFields: missingFields ?? this.missingFields,
      vehicle: vehicle ?? this.vehicle,
      hasPassword: hasPassword ?? this.hasPassword,
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      fullName: json['fullName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      isVerified: json['isVerified'] as bool? ?? false,
      role: UserRole.fromApiValue(json['role'] as String?),
      address: json['address'] as String?,
      age: json['age'] as int?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      isAvailable: json['isAvailable'] as bool? ?? false,
      availableDropoff: json['availableDropoff'] != null
          ? GeoPoint.fromJson(json['availableDropoff'] as Map<String, dynamic>)
          : null,
      availableDepartsAt: json['availableDepartsAt'] as String?,
      onboardingStatus: json['onboardingStatus'] as String?,
      missingFields: (json['missingFields'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      vehicle: json['vehicle'] != null
          ? DriverVehicleModel.fromJson(json['vehicle'] as Map<String, dynamic>)
          : null,
      hasPassword: json['hasPassword'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'email': email,
      'avatarUrl': avatarUrl,
      'isVerified': isVerified,
      'role': role?.apiValue,
      'address': address,
      'age': age,
      'lat': lat,
      'lng': lng,
      'isAvailable': isAvailable,
      'availableDropoff': availableDropoff?.toJson(),
      'availableDepartsAt': availableDepartsAt,
    };
  }
}
