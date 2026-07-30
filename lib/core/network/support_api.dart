import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../current_locale.dart';
import 'api_exception.dart';

/// One turn in the support chat, either from the user or the assistant.
class SupportMessage {
  final String role;
  final String content;

  const SupportMessage({required this.role, required this.content});

  factory SupportMessage.fromJson(Map<String, dynamic> json) {
    return SupportMessage(
      role: json['role'] as String,
      content: json['content'] as String,
    );
  }

  bool get isUser => role == 'user';
}

/// Talks to the Aligo backend's `/api/support` endpoints — an
/// AI-answered support chat (see backend/src/services/supportChatService.js).
class SupportApi {
  final http.Client _client;
  final String _baseUrl;

  SupportApi({http.Client? client, String? baseUrl})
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

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request();
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
  }

  Future<List<SupportMessage>> fetchHistory(String token) async {
    final response = await _send(
      () => _client.get(_endpoint('/api/support/history'), headers: _headers(token)),
    );
    final body = _decode(response);
    final messages = (body['messages'] as List<dynamic>)
        .map((json) => SupportMessage.fromJson(json as Map<String, dynamic>))
        .toList();
    return messages;
  }

  Future<String> sendMessage({required String token, required String message}) async {
    final response = await _send(
      () => _client.post(
        _endpoint('/api/support/message'),
        headers: _headers(token),
        body: jsonEncode({'message': message}),
      ),
    );
    final body = _decode(response);
    return body['reply'] as String;
  }

  /// Clears the unread-messages badge shown on the Home dashboard —
  /// called when the chat screen is opened.
  Future<void> markRead(String token) async {
    await _send(
      () => _client.post(_endpoint('/api/support/read'), headers: _headers(token)),
    );
  }
}
