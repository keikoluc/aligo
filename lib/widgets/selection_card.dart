import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';

/// A compact, professional selection/navigation card — icon in a small
/// tinted tile, title, subtitle, and either a checked/unchecked indicator
/// (when [selected] is set — a toggleable choice, e.g. picking a role) or
/// a plain chevron (when [selected] is left null — a card that just
/// navigates forward, e.g. onboarding's first role step).
///
/// Replaces three near-identical hand-rolled cards that used to each
/// carry their own 48–56px solid-amber icon tile
/// (register_screen.dart's `_SelectableRoleCard`, role_select_screen.dart's
/// `_RoleCard`) — same data, one shared shell instead of copy-pasted ones.
class SelectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Null for a plain "tap to continue" card (trailing chevron). A bool
  /// for a toggleable choice among several cards (trailing check/circle,
  /// border tints amber when true).
  final bool? selected;

  const SelectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isSelected = selected ?? false;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slateLight : AppColors.offWhite,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? scheme.secondary : scheme.outline,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: isSelected
                    ? scheme.secondary.withValues(alpha: isDark ? 0.22 : 0.14)
                    : scheme.outline.withValues(alpha: isDark ? 0.4 : 0.6),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(
                icon,
                color: isSelected ? scheme.secondary : scheme.onSurfaceVariant,
                size: 18,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (selected == null)
              Icon(
                Icons.chevron_right,
                color: scheme.onSurfaceVariant,
                size: 20,
              )
            else
              Icon(
                isSelected ? Icons.check_circle : Icons.circle_outlined,
                color: isSelected ? scheme.secondary : scheme.onSurfaceVariant,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
