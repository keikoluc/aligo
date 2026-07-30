import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../current_locale.dart';
import '../../models/dashboard_model.dart';
import 'api_exception.dart';

/// Talks to the Aligo backend's `/api/notifications` endpoints: the
/// Home dashboard's bell icon list and its read-cursor.
class NotificationsApi {
  final http.Client _client;
  final String _baseUrl;

  NotificationsApi({http.Client? client, String? baseUrl})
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
      );
    }
    return body;
  }

  Future<List<NotificationModel>> fetchList(String token) async {
    final http.Response response;
    try {
      response = await _client.get(
        _endpoint('/api/notifications'),
        headers: _headers(token),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
    final body = _decode(response);
    return (body['notifications'] as List<dynamic>)
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> markRead(String token) async {
    try {
      await _client.post(
        _endpoint('/api/notifications/read'),
        headers: _headers(token),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
  }
}
