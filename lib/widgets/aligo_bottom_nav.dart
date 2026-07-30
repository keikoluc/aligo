import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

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

/// Wide/web layout counterpart of [AligoBottomNav] — a vertical rail
/// instead of stretching a phone-style bar across a desktop-width window.
class AligoNavigationRail extends StatelessWidget {
  final List<NavItemData> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onAction;
  final IconData actionIcon;
  final String? actionLabel;

  const AligoNavigationRail({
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
      elevation: 4,
      child: SafeArea(
        child: SizedBox(
          width: actionLabel != null ? 200 : 88,
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.lg),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: actionLabel != null
                    ? _ExtendedActionButton(icon: actionIcon, label: actionLabel!, onTap: onAction)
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
                  ),
                ),
            ],
          ),
        ),
      ),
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

class _NavItem extends StatelessWidget {
  final NavItemData data;
  final bool selected;
  final VoidCallback onTap;
  final bool vertical;

  const _NavItem({
    required this.data,
    required this.selected,
    required this.onTap,
    this.vertical = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = selected
        ? AppColors.primaryBlue
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: data.label,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: vertical ? AppSpacing.sm : 0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? data.selectedIcon : data.icon, color: color, size: 24),
              const SizedBox(height: 2),
              Text(
                data.label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
