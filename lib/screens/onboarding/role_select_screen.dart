import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import '../../widgets/onboarding/onboarding_shell.dart';
import 'profile_form_screen.dart';

/// First onboarding step after a new account is verified: the user
/// declares which side of the marketplace they're on, which determines
/// what [ProfileFormScreen] asks for next.
class RoleSelectScreen extends StatelessWidget {
  final String token;
  final UserModel user;

  const RoleSelectScreen({super.key, required this.token, required this.user});

  void _selectRole(BuildContext context, UserRole role) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileFormScreen(
          token: token,
          user: user,
          role: role,
          existingVehicle: user.vehicle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isWide = MediaQuery.sizeOf(context).width >= AppBreakpoints.web;

    final List<Widget> tiles = [
      _RoleTile(
        icon: Icons.local_shipping_rounded,
        title: l10n.driverRoleTitle,
        subtitle: l10n.driverRoleSubtitle,
        onTap: () => _selectRole(context, UserRole.driver),
      ),
      _RoleTile(
        icon: Icons.inventory_2_rounded,
        title: l10n.shipperRoleTitle,
        subtitle: l10n.shipperRoleSubtitle,
        onTap: () => _selectRole(context, UserRole.shipper),
      ),
    ];

    return OnboardingShell(
      steps: [
        l10n.registerStepBasicInfo,
        l10n.registerStepVerifyEmail,
        l10n.registerStepCompleteProfile,
      ],
      currentStep: 2,
      maxContentWidth: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.roleSelectTitle,
            style: (isWide ? textTheme.displayMedium : textTheme.headlineLarge)
                ?.copyWith(letterSpacing: -1, height: 1.1),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.roleSelectSubtitle,
            style: textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          if (isWide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tiles[0]),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(child: tiles[1]),
                ],
              ),
            )
          else ...[
            tiles[0],
            const SizedBox(height: AppSpacing.md),
            tiles[1],
          ],
        ],
      ),
    );
  }
}

/// A large, tappable role choice: icon medallion, title, description.
/// Hover/focus lifts the border to amber so the choice feels responsive.
class _RoleTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  State<_RoleTile> createState() => _RoleTileState();
}

class _RoleTileState extends State<_RoleTile> {
  bool _hot = false;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color accent = isDark ? AppColors.amber : AppColors.amberDark;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slateLight : AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(
          color: _hot ? AppColors.amber : scheme.outline,
          width: _hot ? 2 : 1,
        ),
        boxShadow: _hot ? AppShadows.glow(AppColors.amber) : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onHover: (v) => setState(() => _hot = v),
          onFocusChange: (v) => setState(() => _hot = v),
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.amber.withValues(alpha: _hot ? 1 : 0.14),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Icon(
                    widget.icon,
                    size: 30,
                    color: _hot ? AppColors.slate : accent,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  widget.title,
                  style: textTheme.titleLarge?.copyWith(letterSpacing: -0.3),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  widget.subtitle,
                  style: textTheme.bodyMedium?.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
