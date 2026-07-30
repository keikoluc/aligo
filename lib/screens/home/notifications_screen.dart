import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/notifications_api.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/dashboard_model.dart';

/// The Home dashboard's bell icon destination — a plain list of recent
/// transactional events (listing accepted/picked up/delivered/rated).
/// Marks everything read as soon as it's opened.
class NotificationsScreen extends StatefulWidget {
  final String token;

  const NotificationsScreen({super.key, required this.token});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _api = NotificationsApi();
  late Future<List<NotificationModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.fetchList(widget.token);
    _api.markRead(widget.token);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: FutureBuilder<List<NotificationModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : l10n.somethingWentWrong;
            return Center(child: Text(message));
          }
          final notifications = snapshot.data ?? const [];
          if (notifications.isEmpty) {
            return Center(child: Text(l10n.noNotifications));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: notifications.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final n = notifications[index];
              return ListTile(
                tileColor: Theme.of(context).cardColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                leading: const Icon(Icons.notifications_none),
                title: Text(n.title),
                subtitle: n.body != null ? Text(n.body!) : null,
              );
            },
          );
        },
      ),
    );
  }
}
