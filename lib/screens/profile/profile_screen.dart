import 'package:flutter/material.dart';

import '../../core/auth/logout_flow.dart';
import '../../core/current_locale.dart';
import '../../core/storage/locale_storage.dart';
import '../../core/storage/theme_storage.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../main.dart';
import '../../models/user_model.dart';
import '../onboarding/profile_form_screen.dart';
import '../settings/telegram_link_screen.dart';
import 'change_password_screen.dart';
import 'driver_preferences_screen.dart';
import 'payment_history_screen.dart';

/// "Profil" tab of the Home dashboard — absorbs what used to live in the
/// Home screen's side drawer (account summary, Telegram link, appearance
/// & language, logout) now that the drawer is gone in favor of bottom nav.
///
/// Stateful (not the plain display widget it used to be) so "Edit
/// profile" can update what's shown here immediately after a save,
/// without requiring a full app restart to pick up the change — see
/// _openEditProfile below. A restart still fully re-syncs it either way
/// (main.dart re-fetches the account on every launch).
class ProfileScreen extends StatefulWidget {
  final String token;
  final UserModel user;

  const ProfileScreen({super.key, required this.token, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserModel _user = widget.user;

  Future<void> _openEditProfile(BuildContext context) async {
    final UserRole? role = _user.role;
    if (role == null) return; // can't happen once onboarding is complete
    final UserModel? updated = await Navigator.of(context).push<UserModel>(
      MaterialPageRoute<UserModel>(
        builder: (_) => ProfileFormScreen(
          token: widget.token,
          user: _user,
          role: role,
          existingVehicle: _user.vehicle,
          isEditingCompletedProfile: true,
        ),
      ),
    );
    if (updated != null && mounted) {
      setState(() => _user = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          _AccountHeader(user: _user, l10n: l10n),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l10n.editProfileTitle),
                  onTap: () => _openEditProfile(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(l10n.paymentsInvoices),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PaymentHistoryScreen(token: widget.token, user: _user),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.send),
                  title: Text(l10n.telegramTitle),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => TelegramLinkScreen(token: widget.token, user: _user),
                    ),
                  ),
                ),
                if (_user.role == UserRole.driver) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.tune),
                    title: Text(l10n.driverPreferencesTitle),
                    subtitle: Text(l10n.autoDispatchExplainer),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DriverPreferencesScreen(token: widget.token),
                      ),
                    ),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.password_outlined),
                  title: Text(
                    _user.hasPassword ? l10n.changePasswordMenuLabel : l10n.setPasswordMenuLabel,
                  ),
                  onTap: () async {
                    final bool? changed = await Navigator.of(context).push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) => ChangePasswordScreen(token: widget.token, user: _user),
                      ),
                    );
                    if (changed == true && mounted) {
                      setState(() => _user = _user.copyWith(hasPassword: true));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                const _ThemeListTile(),
                const Divider(height: 1),
                const _LanguageListTile(),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: ListTile(
              leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
              title: Text(
                l10n.logout,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: () => confirmLogout(context, l10n),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountHeader extends StatelessWidget {
  final UserModel user;
  final AppLocalizations l10n;

  const _AccountHeader({required this.user, required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: AppColors.slate,
          child: const Icon(Icons.person, color: AppColors.amber, size: 32),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.fullName ?? l10n.aligoCargo, style: Theme.of(context).textTheme.titleLarge),
              Text(l10n.premiumLogisticsAccount, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _ThemeListTile extends StatelessWidget {
  const _ThemeListTile();

  Future<void> _toggleTheme(BuildContext context, bool isDark) async {
    final ThemeMode next = isDark ? ThemeMode.light : ThemeMode.dark;
    await ThemeStorage().saveThemeMode(next.name);
    if (!context.mounted) return;
    AligoApp.setThemeMode(context, next);
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String label = isDark ? l10n.themeDarkLabel : l10n.themeLightLabel;

    return ListTile(
      leading: Icon(isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined),
      title: Text(l10n.themeToggleLabel),
      trailing: Text(label, style: Theme.of(context).textTheme.bodyMedium),
      onTap: () => _toggleTheme(context, isDark),
    );
  }
}

class _LanguageListTile extends StatelessWidget {
  const _LanguageListTile();

  static const List<String> _cycle = ['uz', 'ru', 'en'];

  Future<void> _cycleLanguage(BuildContext context, Locale current) async {
    final int index = _cycle.indexOf(current.languageCode);
    final String next = _cycle[(index + 1) % _cycle.length];
    await LocaleStorage().saveLanguageCode(next);
    if (!context.mounted) return;
    AligoApp.setLocale(context, Locale(next));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<Locale>(
      valueListenable: currentLocaleNotifier,
      builder: (context, locale, _) {
        return ListTile(
          leading: const Icon(Icons.language),
          title: Text(l10n.language),
          trailing: Text(locale.languageCode.toUpperCase()),
          onTap: () => _cycleLanguage(context, locale),
        );
      },
    );
  }
}
