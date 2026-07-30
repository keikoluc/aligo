import 'package:flutter/material.dart';

import '../../core/format/eta_estimator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';

/// Shows the single latest notification inline on the Home dashboard,
/// fetched via the already-existing `NotificationsApi.fetchList` (not a
/// new endpoint — just called from a new place).
class NotificationPreviewTile extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationPreviewTile({super.key, required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Duration elapsed = timeSince(DateTime.parse(notification.createdAt));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: isDark ? AppColors.slateLight : AppColors.offWhite,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Row(
          children: [
            const Icon(Icons.notifications_active_outlined, size: 18, color: AppColors.primaryBlue),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(_relativeLabel(l10n, elapsed), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
    );
  }

  String _relativeLabel(AppLocalizations l10n, Duration elapsed) {
    if (elapsed.inMinutes < 1) return l10n.relativeJustNow;
    if (elapsed.inMinutes < 60) return l10n.relativeMinutesAgoValue(elapsed.inMinutes);
    if (elapsed.inHours < 24) return l10n.relativeHoursAgoValue(elapsed.inHours);
    return l10n.relativeDaysAgoValue(elapsed.inDays);
  }
}
