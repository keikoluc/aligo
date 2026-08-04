import 'package:flutter/material.dart';

import '../core/nav_rail_position.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../l10n/app_localizations.dart';

/// One selectable destination in [AligoBottomNav]/[AligoNavigationRail].
class NavItemData {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const NavItemData({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Phone-width bottom bar: 4 tabs plus a raised circular action button in
/// the middle (mockup's "+"), which pushes a screen rather than selecting
/// a tab — it doesn't participate in [selectedIndex].
class AligoBottomNav extends StatelessWidget {
  final List<NavItemData> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAction;
  final IconData actionIcon;
  final String? actionLabel;

  const AligoBottomNav({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.onAction,
    this.actionIcon = Icons.add,
    this.actionLabel,
  }) : assert(items.length == 4);

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface = isDark ? AppColors.surfaceDark : AppColors.white;

    return Material(
      color: surface,
      elevation: 12,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              Expanded(child: _NavItem(data: items[0], selected: selectedIndex == 0, onTap: () => onSelect(0))),
              Expanded(child: _NavItem(data: items[1], selected: selectedIndex == 1, onTap: () => onSelect(1))),
              SizedBox(
                width: 64,
                child: Transform.translate(
                  offset: const Offset(0, -18),
                  child: _ActionButton(icon: actionIcon, onTap: onAction, tooltip: actionLabel),
                ),
              ),
              Expanded(child: _NavItem(data: items[2], selected: selectedIndex == 2, onTap: () => onSelect(2))),
              Expanded(child: _NavItem(data: items[3], selected: selectedIndex == 3, onTap: () => onSelect(3))),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wide/web layout counterpart of [AligoBottomNav] — a rail placed on
/// whichever edge of the screen [position] names. Left/right render as a
/// vertical sidebar (the original design); top/bottom render the same
/// destinations in a horizontal bar instead.
class AligoNavigationRail extends StatelessWidget {
  final List<NavItemData> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAction;
  final IconData actionIcon;
  final String? actionLabel;

  /// Whether the rail is pinned to its narrow, icon-only width. Ignored
  /// when [position] is top/bottom — a horizontal bar has no "collapsed"
  /// state since it doesn't compete with page width the way a sidebar does.
  final bool collapsed;
  final VoidCallback onToggleCollapse;

  /// Bottom-of-rail "Chiqish" shortcut — the one account action not
  /// already reachable via [items] (Profile/Support are already tabs in
  /// the list above, so they aren't duplicated here).
  final VoidCallback onLogout;
  final String logoutLabel;

  /// Which screen edge the rail sits on, and the callback to change it —
  /// wired to the rail's own position-switcher button so the user can
  /// relocate it without a separate settings screen.
  final NavRailPosition position;
  final ValueChanged<NavRailPosition> onChangePosition;

  const AligoNavigationRail({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
    required this.onAction,
    required this.collapsed,
    required this.onToggleCollapse,
    required this.onLogout,
    required this.logoutLabel,
    required this.position,
    required this.onChangePosition,
    this.actionIcon = Icons.add,
    this.actionLabel,
  }) : assert(items.length == 4);

  bool get _horizontal => position == NavRailPosition.top || position == NavRailPosition.bottom;

  @override
  Widget build(BuildContext context) {
    return _horizontal ? _buildHorizontal(context) : _buildVertical(context);
  }

  Widget _buildHorizontal(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface = isDark ? AppColors.surfaceDark : AppColors.white;

    return Material(
      color: surface,
      elevation: 4,
      child: SafeArea(
        top: position == NavRailPosition.top,
        bottom: position == NavRailPosition.bottom,
        child: SizedBox(
          height: 84,
          child: Row(
            children: [
              const SizedBox(width: AppSpacing.sm),
              _PositionSwitcherButton(position: position, onChanged: onChangePosition),
              const SizedBox(width: AppSpacing.md),
              actionLabel != null
                  ? _ExtendedActionButton(icon: actionIcon, label: actionLabel!, onTap: onAction)
                  : _ActionButton(icon: actionIcon, onTap: onAction),
              const SizedBox(width: AppSpacing.lg),
              for (int i = 0; i < items.length; i++)
                Expanded(
                  child: _NavItem(
                    data: items[i],
                    selected: selectedIndex == i,
                    onTap: () => onSelect(i),
                    vertical: true,
                  ),
                ),
              const SizedBox(width: AppSpacing.md),
              const VerticalDivider(width: 1, indent: AppSpacing.md, endIndent: AppSpacing.md),
              IconButton(
                icon: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
                tooltip: logoutLabel,
                onPressed: onLogout,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVertical(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color surface = isDark ? AppColors.surfaceDark : AppColors.white;
    final bool showLabels = !collapsed;
    final String? effectiveActionLabel = showLabels ? actionLabel : null;

    return Material(
      color: surface,
      elevation: 4,
      child: SafeArea(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          width: collapsed ? 88 : 200,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _PositionSwitcherButton(position: position, onChanged: onChangePosition),
                  IconButton(
                    icon: Icon(collapsed ? Icons.chevron_right : Icons.chevron_left),
                    tooltip: collapsed ? 'Expand' : 'Collapse',
                    onPressed: onToggleCollapse,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: effectiveActionLabel != null
                    ? _ExtendedActionButton(icon: actionIcon, label: effectiveActionLabel, onTap: onAction)
                    : _ActionButton(icon: actionIcon, onTap: onAction),
              ),
              const SizedBox(height: AppSpacing.lg),
              for (int i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: _NavItem(
                    data: items[i],
                    selected: selectedIndex == i,
                    onTap: () => onSelect(i),
                    vertical: true,
                    showLabel: showLabels,
                  ),
                ),
              const Spacer(),
              const Divider(height: 1, indent: AppSpacing.md, endIndent: AppSpacing.md),
              const SizedBox(height: AppSpacing.xs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  onTap: onLogout,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                    child: Row(
                      mainAxisAlignment: showLabels ? MainAxisAlignment.start : MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout, color: Theme.of(context).colorScheme.error, size: 22),
                        if (showLabels) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              logoutLabel,
                              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).colorScheme.error,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icon button that opens a menu of the four [NavRailPosition] choices —
/// the rail's self-contained way to let the user relocate it, without a
/// dedicated settings screen.
class _PositionSwitcherButton extends StatelessWidget {
  final NavRailPosition position;
  final ValueChanged<NavRailPosition> onChanged;

  const _PositionSwitcherButton({required this.position, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Map<NavRailPosition, String> labels = {
      NavRailPosition.left: l10n.navPositionLeft,
      NavRailPosition.right: l10n.navPositionRight,
      NavRailPosition.top: l10n.navPositionTop,
      NavRailPosition.bottom: l10n.navPositionBottom,
    };

    return PopupMenuButton<NavRailPosition>(
      icon: const Icon(Icons.open_with, size: 20),
      tooltip: l10n.navMovePosition,
      onSelected: onChanged,
      itemBuilder: (context) => NavRailPosition.values
          .map(
            (value) => PopupMenuItem<NavRailPosition>(
              value: value,
              child: Row(
                children: [
                  SizedBox(
                    width: 20,
                    child: value == position ? const Icon(Icons.check, size: 18) : null,
                  ),
                  const SizedBox(width: 8),
                  Text(labels[value]!),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const _ActionButton({required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: Curves.elasticOut,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Material(
        color: AppColors.primaryBlue,
        shape: const CircleBorder(),
        elevation: 6,
        shadowColor: AppColors.primaryBlue.withValues(alpha: 0.4),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Tooltip(
            message: tooltip ?? '',
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Icon(icon, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wide/rail-only variant: an icon + role-aware label pill that scales in
/// on first build (the mockup's "floating button expands with animation").
class _ExtendedActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ExtendedActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      builder: (context, value, child) => Transform.scale(
        scale: 0.85 + 0.15 * value,
        child: Opacity(opacity: value.clamp(0, 1), child: child),
      ),
      child: Material(
        color: AppColors.primaryBlue,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        elevation: 6,
        shadowColor: AppColors.primaryBlue.withValues(alpha: 0.4),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final NavItemData data;
  final bool selected;
  final VoidCallback onTap;
  final bool vertical;

  /// Whether to show the text label under the icon. Only meaningful when
  /// [vertical] is true (the collapsed rail hides labels); the bottom nav
  /// always shows its label regardless of this flag.
  final bool showLabel;

  const _NavItem({
    required this.data,
    required this.selected,
    required this.onTap,
    this.vertical = false,
    this.showLabel = true,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final bool selected = widget.selected;
    final NavItemData data = widget.data;
    final Color unselectedColor = Theme.of(context).colorScheme.onSurfaceVariant;
    final Color iconColor = selected ? Colors.white : unselectedColor;
    final Color labelColor = selected ? AppColors.primaryBlue : unselectedColor;

    // The rail (vertical) gets the "premium sidebar" treatment — a filled
    // pill behind the selected icon plus a left indicator bar. The bottom
    // nav (horizontal, phone-width) is left exactly as it was: a plain
    // icon-swap + color change, no background/hover chip.
    final Widget iconBadge = widget.vertical
        ? AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primaryBlue
                  : (_hovering ? AppColors.primaryBlue.withValues(alpha: 0.08) : Colors.transparent),
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            alignment: Alignment.center,
            child: Icon(selected ? data.selectedIcon : data.icon, color: iconColor, size: 24),
          )
        : Icon(selected ? data.selectedIcon : data.icon, color: labelColor, size: 24);

    final bool showLabel = !widget.vertical || widget.showLabel;

    final Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        iconBadge,
        if (showLabel) ...[
          const SizedBox(height: 2),
          Text(
            data.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: labelColor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );

    final Widget tappable = Semantics(
      button: true,
      selected: selected,
      label: data.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: widget.onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: widget.vertical ? AppSpacing.sm : 0),
          child: content,
        ),
      ),
    );

    final Widget hoverable = MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: tappable,
    );

    if (!widget.vertical) return hoverable;

    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          width: 3,
          height: 24,
          margin: const EdgeInsets.only(right: 4),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
        ),
        Expanded(child: hoverable),
      ],
    );
  }
}
