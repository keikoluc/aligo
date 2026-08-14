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

/// Result of submitting the registration form — the account exists but
/// is pending (unverified) until the email OTP is confirmed, so there's
/// no session token yet, just where the code was sent.
class RegisterResult {
  final String email;
  final int retryAfterSeconds;

  const RegisterResult({required this.email, required this.retryAfterSeconds});
}

/// Thrown when a resend/OTP-send endpoint is on cooldown — carries how
/// long the caller should wait before trying again.
class RateLimitException extends ApiException {
  final int retryAfterSeconds;

  const RateLimitException(super.message, {required this.retryAfterSeconds});
}

/// Thrown by login when the phone number belongs to a real account that
/// simply hasn't set a password yet (predates password login, or signed
/// up via Google) — the UI should route straight to "forgot password",
/// which doubles as the first-password-set flow for this case.
class NoPasswordSetException extends ApiException {
  const NoPasswordSetException(super.message);
}

/// Talks to the Aligo backend's `/api/auth` endpoints. Daily login is
/// phone + password (see [login]); email OTP is only ever used to verify
/// a brand-new registration ([verifyEmail]/[resendVerification]) or to
/// recover/set a password ([forgotPassword]/[resetPassword]) — never as
/// a normal sign-in step.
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
      final String message = body['error'] as String? ?? currentL10n.somethingWentWrong;
      if (response.statusCode == 429 && body['retryAfterSeconds'] != null) {
        throw RateLimitException(message, retryAfterSeconds: body['retryAfterSeconds'] as int);
      }
      if (body['reason'] == 'no_password_set') {
        throw NoPasswordSetException(message);
      }
      throw ApiException(message, statusCode: response.statusCode);
    }
    return body;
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

  AuthResult _toAuthResult(Map<String, dynamic> body) {
    return AuthResult(
      token: body['token'] as String,
      user: UserModel.fromJson(body['user'] as Map<String, dynamic>),
    );
  }

  Future<RegisterResult> register({
    required String fullName,
    required String phone,
    required String email,
    required String password,
    required String passwordConfirm,
    required UserRole role,
  }) async {
    final response = await _post('/api/auth/register', {
      'fullName': fullName,
      'phone': phone,
      'email': email,
      'password': password,
      'passwordConfirm': passwordConfirm,
      'role': role.apiValue,
    });
    final body = _decode(response);
    return RegisterResult(
      email: body['email'] as String,
      retryAfterSeconds: (body['retryAfterSeconds'] as num?)?.toInt() ?? 0,
    );
  }

  Future<AuthResult> verifyEmail({required String email, required String code}) async {
    final response = await _post('/api/auth/verify-email', {'email': email, 'code': code});
    return _toAuthResult(_decode(response));
  }

  /// Returns 0 on success (a new code was sent). A cooldown still in
  /// effect throws [RateLimitException] instead of returning a number,
  /// so callers can't accidentally treat "still waiting" as "sent".
  Future<void> resendVerification(String email) async {
    final response = await _post('/api/auth/resend-verification', {'email': email});
    _decode(response);
  }

  Future<AuthResult> login({required String phone, required String password}) async {
    final response = await _post('/api/auth/login', {'phone': phone, 'password': password});
    return _toAuthResult(_decode(response));
  }

  /// Always succeeds from the caller's point of view (the backend never
  /// reveals whether the phone matched an account) — throws only on a
  /// genuine network/rate-limit failure.
  Future<void> forgotPassword(String phone) async {
    final response = await _post('/api/auth/forgot-password', {'phone': phone});
    _decode(response);
  }

  Future<AuthResult> resetPassword({
    required String phone,
    required String code,
    required String newPassword,
    required String newPasswordConfirm,
  }) async {
    final response = await _post('/api/auth/reset-password', {
      'phone': phone,
      'code': code,
      'newPassword': newPassword,
      'newPasswordConfirm': newPasswordConfirm,
    });
    return _toAuthResult(_decode(response));
  }

  Future<AuthResult> signInWithGoogle(String idToken) async {
    final response = await _post('/api/auth/google', {'idToken': idToken});
    return _toAuthResult(_decode(response));
  }
}
