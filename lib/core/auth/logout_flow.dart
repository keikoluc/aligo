import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../screens/auth/login_screen.dart';
import '../storage/session_storage.dart';

/// Shared "Chiqish" flow: confirm dialog → clear the stored session →
/// drop the user back on [LoginScreen]. Used by both the Profile tab and
/// the wide-layout nav rail's bottom shortcut so the two entry points
/// can't drift out of sync.
Future<void> confirmLogout(BuildContext context, AppLocalizations l10n) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.logout),
      content: Text(l10n.logoutConfirmText),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(MaterialLocalizations.of(dialogContext).cancelButtonLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            l10n.logout,
            style: TextStyle(color: Theme.of(dialogContext).colorScheme.error),
          ),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  await SessionStorage().clear();
  if (!context.mounted) return;
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}
