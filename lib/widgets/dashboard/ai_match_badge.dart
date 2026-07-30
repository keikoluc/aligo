import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

/// Small circular "AI match" percentage indicator with an optional
/// checklist underneath — see `core/format/dashboard_scoring.dart` for how
/// the percentage is computed (a transparent heuristic, not a real model).
class AiMatchBadge extends StatelessWidget {
  final int percent;
  final bool nearby;
  final bool highRating;
  final bool recommended;
  final bool compact;

  const AiMatchBadge({
    super.key,
    required this.percent,
    this.nearby = false,
    this.highRating = false,
    this.recommended = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    if (compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.primaryBlue.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 12, color: AppColors.primaryBlue),
            const SizedBox(width: 3),
            Text(
              l10n.aiMatchPercentValue(percent),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.primaryBlueDark,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: percent / 100),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 4,
                  backgroundColor: AppColors.primaryBlue.withValues(alpha: 0.12),
                  valueColor: const AlwaysStoppedAnimation(AppColors.primaryBlue),
                ),
              ),
              Text(
                '$percent%',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.aiMatchLabel, style: Theme.of(context).textTheme.labelMedium),
              if (nearby) _ChecklistLine(l10n.aiMatchNearby),
              if (highRating) _ChecklistLine(l10n.aiMatchHighRating),
              if (recommended) _ChecklistLine(l10n.aiMatchRecommended),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChecklistLine extends StatelessWidget {
  final String text;

  const _ChecklistLine(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, size: 12, color: AppColors.success),
        const SizedBox(width: 4),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
