import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// A small looping green dot + "Online" label — the API doesn't return a
/// last-active timestamp, so this intentionally shows presence only, not
/// a fabricated "seen 2 minutes ago" text.
class PulsingOnlineDot extends StatefulWidget {
  const PulsingOnlineDot({super.key});

  @override
  State<PulsingOnlineDot> createState() => _PulsingOnlineDotState();
}

class _PulsingOnlineDotState extends State<PulsingOnlineDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final double t = _controller.value;
            return Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.success,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withValues(alpha: 0.5 * (1 - t)),
                    blurRadius: 2 + 6 * t,
                    spreadRadius: 1 + 3 * t,
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          l10n.onlineStatusLabel,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.success),
        ),
      ],
    );
  }
}
