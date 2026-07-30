/// A transparent, explainable "AI match" percentage for a nearby driver or
/// cargo card — not a real ML model, just a weighted blend of fields the
/// dashboard API already returns (distance, rating, and the backend's own
/// `recommended` flag). Mirrors the same honesty constraint the backend's
/// own recommendation scoring documents (see dashboardService.js).
int aiMatchPercent({
  required double distanceKm,
  double? ratingAvg,
  required bool recommended,
}) {
  final double proximityScore = (25 - distanceKm * 1.5).clamp(0, 25);
  final double ratingScore = ((ratingAvg ?? 3.5) / 5) * 15;
  double percent = 60 + proximityScore + ratingScore;
  // Never contradict the backend's own recommendation — if it already
  // flagged this as a top pick, the displayed score shouldn't undersell it.
  if (recommended && percent < 90) percent = 90;
  return percent.clamp(0, 99).round();
}
