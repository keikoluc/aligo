import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../current_locale.dart';
import '../../models/dashboard_model.dart';
import 'api_exception.dart';

/// Talks to the Aligo backend's `/api/dashboard` endpoint: the single
/// aggregated payload behind the Home dashboard (see
/// backend/src/routes/dashboard.js).
class DashboardApi {
  final http.Client _client;
  final String _baseUrl;

  DashboardApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? AppConfig.backendBaseUrl;

  Uri _endpoint(String path, [Map<String, String>? query]) =>
      Uri.parse('$_baseUrl$path').replace(queryParameters: query);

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
      );
    }
    return body;
  }

  Future<DashboardHomeModel> fetchHome({
    required String token,
    double? lat,
    double? lng,
  }) async {
    final http.Response response;
    try {
      response = await _client.get(
        _endpoint('/api/dashboard/home', {
          if (lat != null) 'lat': lat.toString(),
          if (lng != null) 'lng': lng.toString(),
        }),
        headers: _headers(token),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
    final body = _decode(response);
    return DashboardHomeModel.fromJson(body);
  }
}
