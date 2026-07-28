import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../current_locale.dart';
import '../../models/user_model.dart';
import 'api_exception.dart';

/// Result of a successful authentication call: a session token paired
/// with the authenticated user's profile.
class AuthResult {
  final String token;
  final UserModel user;

  const AuthResult({required this.token, required this.user});
}

/// Result of verifying an OTP code: either the email already belongs to
/// an account (`authResult` is set) or it's brand-new and has to go
/// through registration next (`registrationToken` is set instead).
class OtpVerifyResult {
  final AuthResult? authResult;
  final String? registrationToken;

  bool get needsRegistration => registrationToken != null;

  const OtpVerifyResult.loggedIn(AuthResult result)
    : authResult = result,
      registrationToken = null;

  const OtpVerifyResult.needsRegistration(String token)
    : authResult = null,
      registrationToken = token;
}

/// Talks to the Aligo backend's `/api/auth` endpoints: email OTP
/// verification and Google Sign-In token exchange.
class AuthApi {
  final http.Client _client;
  final String _baseUrl;

  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? AppConfig.backendBaseUrl;

  Uri _endpoint(String path) => Uri.parse('$_baseUrl$path');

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

  Future<void> sendOtp(String email) async {
    final http.Response response = await _post('/api/auth/otp/send', {
      'email': email,
    });
    _decode(response);
  }

  Future<OtpVerifyResult> verifyOtp({
    required String email,
    required String code,
  }) async {
    final http.Response response = await _post('/api/auth/otp/verify', {
      'email': email,
      'code': code,
    });
    final Map<String, dynamic> body = _decode(response);
    if (body['needsRegistration'] == true) {
      return OtpVerifyResult.needsRegistration(
        body['registrationToken'] as String,
      );
    }
    return OtpVerifyResult.loggedIn(_toAuthResult(body));
  }

  /// Creates the account for an email that just passed OTP verification
  /// but had no account yet — see [verifyOtp]'s `needsRegistration` case.
  Future<AuthResult> register({
    required String registrationToken,
    required String fullName,
    required UserRole role,
  }) async {
    final http.Response response = await _post('/api/auth/register', {
      'registrationToken': registrationToken,
      'fullName': fullName,
      'role': role.apiValue,
    });
    return _toAuthResult(_decode(response));
  }

  Future<AuthResult> signInWithGoogle(String idToken) async {
    final http.Response response = await _post('/api/auth/google', {
      'idToken': idToken,
    });
    return _toAuthResult(_decode(response));
  }

  AuthResult _toAuthResult(Map<String, dynamic> body) {
    return AuthResult(
      token: body['token'] as String,
      user: UserModel.fromJson(body['user'] as Map<String, dynamic>),
    );
  }

  Future<http.Response> _post(String path, Map<String, dynamic> body) async {
    try {
      return await _client.post(
        _endpoint(path),
        headers: {
          'Content-Type': 'application/json',
          'X-App-Locale': currentLocaleNotifier.value.languageCode,
        },
        body: jsonEncode(body),
      );
    } on http.ClientException {
      throw ApiException(currentL10n.couldNotReachServer);
    }
  }
}
