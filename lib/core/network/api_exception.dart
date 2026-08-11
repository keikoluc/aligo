/// Thrown when the Aligo backend returns an error response or the
/// request otherwise fails to complete.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Thrown when an operation is rejected because the account hasn't
/// finished onboarding yet (backend `code: 'PROFILE_INCOMPLETE'` — see
/// onboardingService.js). [onboardingStatus] says exactly which step is
/// missing (`role_required`/`profile_required`/`vehicle_required`), so
/// the UI can route straight to the right screen instead of just showing
/// an error message.
class ProfileIncompleteException extends ApiException {
  final String? onboardingStatus;

  const ProfileIncompleteException(super.message, {this.onboardingStatus, super.statusCode});
}
