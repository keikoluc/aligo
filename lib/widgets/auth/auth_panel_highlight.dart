import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// The desktop side panel's default content (see [AuthSidePanel]) on
/// Login and every password-recovery screen — a small tinted icon
/// badge, a headline, and a subtext line. Deliberately plain: an earlier
/// version drew a hand-illustrated dashed route line with dot markers
/// here, which read as a cheap decorative doodle rather than "serious
/// logistics tech" — real B2B products (Stripe, Linear, Vercel) lean on
/// clean typography over illustration for this kind of panel, so this
/// does the same instead of trying to out-illustrate a real map.
class AuthPanelHighlight extends StatelessWidget {
  final String headline;
  final String subtext;

  const AuthPanelHighlight({
    super.key,
    required this.headline,
    required this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.secondary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(
            Icons.local_shipping_outlined,
            color: scheme.secondary,
            size: 22,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          headline,
          style: textTheme.headlineMedium?.copyWith(color: scheme.onSurface),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          subtext,
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
