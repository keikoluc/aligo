import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_model.dart';
import '../../widgets/selection_card.dart';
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
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.roleSelectTitle, style: textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text(l10n.roleSelectSubtitle, style: textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.xl),
              SelectionCard(
                icon: Icons.local_shipping_outlined,
                title: l10n.driverRoleTitle,
                subtitle: l10n.driverRoleSubtitle,
                onTap: () => _selectRole(context, UserRole.driver),
              ),
              const SizedBox(height: AppSpacing.md),
              SelectionCard(
                icon: Icons.inventory_2_outlined,
                title: l10n.shipperRoleTitle,
                subtitle: l10n.shipperRoleSubtitle,
                onTap: () => _selectRole(context, UserRole.shipper),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
