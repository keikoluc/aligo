import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../current_locale.dart';
import '../../models/cargo_listing_model.dart' show GeoPoint;
import '../../models/driver_vehicle_model.dart';
import '../../models/user_model.dart';
import 'api_exception.dart';

/// Talks to the Aligo backend's `/api/profile` endpoint: saving the
/// role/profile data collected during onboarding.
class ProfileApi {
  final http.Client _client;
  final String _baseUrl;

  ProfileApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? AppConfig.backendBaseUrl;

  Uri _endpoint(String path) => Uri.parse('$_baseUrl$path');

  Map<String, String> _headers(String token) => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $token',
    'X-App-Locale': currentLocaleNotifier.value.languageCode,
  };

  Map<String, dynamic> _decode(http.Response response) {
    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (body['code'] == 'PROFILE_INCOMPLETE') {
        throw ProfileIncompleteException(
          body['error'] as String? ?? currentL10n.somethingWentWrong,
          onboardingStatus: body['onboardingStatus'] as String?,
          statusCode: response.statusCode,
        );
      }
      throw ApiException(
        body['error'] as String? ?? currentL10n.somethingWentWrong,
        statusCode: response.statusCode,
      );
    }
    return body;
  }

  /// Resumes a session from a stored token alone (see SessionStorage) —
  /// used at app launch so a returning user lands back in the app
  /// instead of on the login screen.
  Future<UserModel> getMe({required String token}) async {
    final http.Response response;
    try {
      response = await _client.get(
        _endpoint('/api/profile'),
        headers: _headers(token),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
    final Map<String, dynamic> body = _decode(response);
    return UserModel.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<UserModel> saveProfile({
    required String token,
    required UserRole role,
    required String fullName,
    required String phone,
    required String address,
    required int age,
    DriverVehicleModel? vehicle,
    double? lat,
    double? lng,
  }) async {
    final http.Response response;
    try {
      response = await _client.put(
        _endpoint('/api/profile'),
        headers: _headers(token),
        body: jsonEncode({
          'role': role.apiValue,
          'fullName': fullName,
          'phone': phone,
          'address': address,
          'age': age,
          if (vehicle != null) 'vehicle': vehicle.toJson(),
          'lat': ?lat,
          'lng': ?lng,
        }),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }

    final Map<String, dynamic> body = _decode(response);
    return UserModel.fromJson(body['user'] as Map<String, dynamic>);
  }

  /// Toggles a driver's "ready for work" presence, optionally declaring
  /// where they're headed — powers a shipper's "nearby drivers" section.
  /// Going offline (`isAvailable: false`) clears any declared destination.
  Future<UserModel> setAvailability({
    required String token,
    required bool isAvailable,
    double? lat,
    double? lng,
    GeoPoint? dropoff,
    DateTime? departsAt,
  }) async {
    final http.Response response;
    try {
      response = await _client.put(
        _endpoint('/api/profile/availability'),
        headers: _headers(token),
        body: jsonEncode({
          'isAvailable': isAvailable,
          'lat': ?lat,
          'lng': ?lng,
          'dropoff': ?dropoff?.toJson(),
          'departsAt': ?departsAt?.toIso8601String(),
        }),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
    final Map<String, dynamic> body = _decode(response);
    return UserModel.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<void> registerPushToken({
    required String token,
    required String fcmToken,
  }) async {
    final http.Response response;
    try {
      response = await _client.put(
        _endpoint('/api/profile/push-token'),
        headers: _headers(token),
        body: jsonEncode({'fcmToken': fcmToken}),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
    _decode(response);
  }

  /// Changes (or, for a Google-only account with no `password_hash` yet,
  /// sets for the first time) the account's password — see
  /// `PUT /api/profile/password`. [currentPassword] is only required
  /// when [UserModel.hasPassword] is already true; the backend enforces
  /// that too, so omitting it for a passwordless account is fine.
  Future<UserModel> changePassword({
    required String token,
    String? currentPassword,
    required String newPassword,
    required String newPasswordConfirm,
  }) async {
    final http.Response response;
    try {
      response = await _client.put(
        _endpoint('/api/profile/password'),
        headers: _headers(token),
        body: jsonEncode({
          'currentPassword': ?currentPassword,
          'newPassword': newPassword,
          'newPasswordConfirm': newPasswordConfirm,
        }),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
    final Map<String, dynamic> body = _decode(response);
    return UserModel.fromJson(body['user'] as Map<String, dynamic>);
  }
}
