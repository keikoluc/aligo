// Pure time-estimation helpers shared by the dashboard cards. None of
// these call the network or format localized text themselves — callers
// turn the returned Duration into a localized string (see
// AppLocalizations' etaHoursMinutes/etaMinutesOnly and friends), so
// the same math works across en/ru/uz.

/// Distance-only travel-time estimate — the API returns no routing
/// duration, so this is explicitly an approximation at an assumed average
/// speed, never presented as exact.
Duration estimateTravelTime(double distanceKm, {double avgSpeedKmh = 45}) {
  final int minutes = ((distanceKm / avgSpeedKmh) * 60).round().clamp(1, 24 * 60);
  return Duration(minutes: minutes);
}

/// Time remaining until [deadline], or null if it has already passed.
Duration? timeUntil(DateTime deadline) {
  final Duration diff = deadline.difference(DateTime.now());
  return diff.isNegative ? null : diff;
}

/// Time elapsed since [moment] — used for "X minutes ago" notification
/// previews.
Duration timeSince(DateTime moment) => DateTime.now().difference(moment);
