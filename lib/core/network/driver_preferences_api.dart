import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../current_locale.dart';
import '../../models/driver_preferences_model.dart';
import 'api_exception.dart';

/// Talks to the Aligo backend's `/api/profile/preferences` endpoints — a
/// driver's dispatch-behavior settings ("what work will ALIGO bring me"),
/// separate from the vehicle-capability fields ProfileApi.saveProfile
/// writes during onboarding.
class DriverPreferencesApi {
  final http.Client _client;
  final String _baseUrl;

  DriverPreferencesApi({http.Client? client, String? baseUrl})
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
      throw ApiException(
        body['error'] as String? ?? currentL10n.somethingWentWrong,
        statusCode: response.statusCode,
      );
    }
    return body;
  }

  Future<DriverPreferencesModel> getPreferences({required String token}) async {
    final http.Response response;
    try {
      response = await _client.get(
        _endpoint('/api/profile/preferences'),
        headers: _headers(token),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
    final body = _decode(response);
    return DriverPreferencesModel.fromJson(
      body['preferences'] as Map<String, dynamic>,
    );
  }

  Future<DriverPreferencesModel> savePreferences({
    required String token,
    required DriverPreferencesModel preferences,
  }) async {
    final http.Response response;
    try {
      response = await _client.put(
        _endpoint('/api/profile/preferences'),
        headers: _headers(token),
        body: jsonEncode(preferences.toJson()),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
    final body = _decode(response);
    return DriverPreferencesModel.fromJson(
      body['preferences'] as Map<String, dynamic>,
    );
  }
}
