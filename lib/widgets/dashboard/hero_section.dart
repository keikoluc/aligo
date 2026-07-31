import 'package:flutter/material.dart';

import '../../core/storage/theme_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../main.dart';
import '../../models/dashboard_model.dart';
import '../../models/user_model.dart';

/// Smart hero replacing the old plain greeting: daypart-aware welcome, a
/// time-of-day icon (not real weather — no such data source exists), and
/// an animated "today around you" summary built from counts already
/// present in [DashboardHomeModel] (no new backend field).
class HeroSection extends StatelessWidget {
  final UserModel user;
  final int nearbyDriverCount;
  final int cargoCount;
  final int urgentCount;
  final DashboardBadges badges;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenMessages;
  final VoidCallback onOpenProfile;

  const HeroSection({
    super.key,
    required this.user,
    required this.nearbyDriverCount,
    required this.cargoCount,
    required this.urgentCount,
    required this.badges,
    required this.onOpenNotifications,
    required this.onOpenMessages,
    required this.onOpenProfile,
  });

  String _greeting(AppLocalizations l10n) {
    final int hour = DateTime.now().hour;
    final String name = user.fullName?.split(' ').first ?? l10n.aligoCargo;
    if (hour < 12) return l10n.greetingMorningValue(name);
    if (hour < 18) return l10n.greetingAfternoonValue(name);
    return l10n.greetingEveningValue(name);
  }

  IconData _daypartIcon() {
    final int hour = DateTime.now().hour;
    return (hour >= 6 && hour < 19) ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: AppColors.primaryBlue),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      user.address ?? l10n.aligoCargo,
                      style: Theme.of(context).textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            _BadgeIcon(
              icon: Icons.notifications_none,
              count: badges.unreadNotifications,
              onTap: onOpenNotifications,
            ),
            const SizedBox(width: AppSpacing.sm),
            _BadgeIcon(
              icon: Icons.chat_bubble_outline,
              count: badges.unreadMessages,
              onTap: onOpenMessages,
            ),
            const SizedBox(width: AppSpacing.sm),
            const _ThemeToggleButton(),
            const SizedBox(width: AppSpacing.sm),
            _AvatarButton(user: user, onTap: onOpenProfile),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: Text(_greeting(l10n), style: Theme.of(context).textTheme.headlineMedium),
            ),
            Icon(_daypartIcon(), size: 28, color: AppColors.amber),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _TodaySummary(nearbyDriverCount: nearbyDriverCount, cargoCount: cargoCount, urgentCount: urgentCount),
      ],
    );
  }
}

class _TodaySummary extends StatelessWidget {
  final int nearbyDriverCount;
  final int cargoCount;
  final int urgentCount;

  const _TodaySummary({
    required this.nearbyDriverCount,
    required this.cargoCount,
    required this.urgentCount,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    if (nearbyDriverCount == 0 && cargoCount == 0 && urgentCount == 0) {
      return const SizedBox.shrink();
    }
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slateLight : AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.todayAroundYouLabel, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              if (nearbyDriverCount > 0)
                _CountUp(icon: '🚛', value: nearbyDriverCount, label: l10n.summaryDriversLabel),
              if (cargoCount > 0)
                _CountUp(icon: '📦', value: cargoCount, label: l10n.summaryCargoLabel),
              if (urgentCount > 0)
                _CountUp(icon: '⚡', value: urgentCount, label: l10n.summaryUrgentLabel),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountUp extends StatelessWidget {
  final String icon;
  final int value;
  final String label;

  const _CountUp({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 6),
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: value),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, count, _) => Text(
            '$count',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.primaryBlue),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _BadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;
  final VoidCallback onTap;

  const _BadgeIcon({required this.icon, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(onPressed: onTap, icon: Icon(icon)),
        Positioned(
          right: 4,
          top: 4,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
            child: count > 0
                ? Container(
                    key: ValueKey(count),
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.error,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      count > 9 ? '9+' : count.toString(),
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('empty')),
          ),
        ),
      ],
    );
  }
}

/// Same toggle as the Profile tab's theme tile — reuses the exact same
/// persist-then-apply calls (`ThemeStorage` + `AligoApp.setThemeMode`) so
/// the header shortcut and the Profile settings stay in sync.
class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  Future<void> _toggleTheme(BuildContext context, bool isDark) async {
    final ThemeMode next = isDark ? ThemeMode.light : ThemeMode.dark;
    await ThemeStorage().saveThemeMode(next.name);
    if (!context.mounted) return;
    AligoApp.setThemeMode(context, next);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      onPressed: () => _toggleTheme(context, isDark),
      icon: Icon(isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
    );
  }
}

/// Compact avatar shown in the dashboard header — the user's initials on
/// a brand-blue circle, tapping it opens the Profile tab.
class _AvatarButton extends StatelessWidget {
  final UserModel user;
  final VoidCallback onTap;

  const _AvatarButton({required this.user, required this.onTap});

  String get _initials {
    final String? name = user.fullName?.trim();
    if (name == null || name.isEmpty) return '?';
    final List<String> parts = name.split(RegExp(r'\s+'));
    final String first = parts[0].substring(0, 1);
    final String second = parts.length > 1 ? parts[1].substring(0, 1) : '';
    return (first + second).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: user.fullName,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.primaryBlue, shape: BoxShape.circle),
          child: Text(
            _initials,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
      ),
    );
  }
}
