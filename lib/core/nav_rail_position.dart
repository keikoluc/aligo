/// Where the wide/web layout's nav rail sits around the dashboard content.
/// User-chosen via the rail's own position-switcher button and persisted
/// with [NavPositionStorage] — phone widths always use the bottom bar
/// ([AligoBottomNav]) regardless of this setting.
enum NavRailPosition {
  left,
  right,
  top,
  bottom;

  static NavRailPosition fromName(String? name) {
    return NavRailPosition.values.firstWhere(
      (value) => value.name == name,
      orElse: () => NavRailPosition.left,
    );
  }
}
