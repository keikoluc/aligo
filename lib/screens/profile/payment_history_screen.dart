import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/cargo_categories.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/cargo_api.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import '../../models/user_model.dart';

/// "To'lovlar va hisob-fakturalar" — there's no separate billing/invoicing
/// system in ALIGO (shippers and drivers settle directly, the platform
/// doesn't process payments), so this is a shipper's spend / driver's
/// earnings history built from their own completed listings — the same
/// data MonthlyStatsCard summarizes for "this month", just the full
/// history with one row per transaction.
class PaymentHistoryScreen extends StatefulWidget {
  final String token;
  final UserModel user;

  const PaymentHistoryScreen({super.key, required this.token, required this.user});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> {
  final _cargoApi = CargoApi();
  late Future<List<CargoListingModel>> _future;

  bool get _isShipper => widget.user.role == UserRole.shipper;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<CargoListingModel>> _load() async {
    final all = _isShipper
        ? await _cargoApi.fetchMine(widget.token)
        : await _cargoApi.fetchDeliveries(widget.token);
    final completed = all.where((l) => l.status == CargoListingStatus.completed).toList()
      ..sort((a, b) => (b.completedAt ?? b.createdAt).compareTo(a.completedAt ?? a.createdAt));
    return completed;
  }

  void _refresh() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.paymentsInvoices)),
      body: FutureBuilder<List<CargoListingModel>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            final message = snapshot.error is ApiException
                ? (snapshot.error as ApiException).message
                : l10n.somethingWentWrong;
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: AppSpacing.md),
                    ElevatedButton(onPressed: _refresh, child: Text(l10n.retryButton)),
                  ],
                ),
              ),
            );
          }

          final listings = snapshot.data!;
          if (listings.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(l10n.noPaymentHistory, textAlign: TextAlign.center),
              ),
            );
          }

          final double total = listings.fold(0, (sum, l) => sum + l.price);

          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: listings.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _TotalSummaryCard(
                    total: total,
                    count: listings.length,
                    isShipper: _isShipper,
                  );
                }
                return _PaymentRow(listing: listings[index - 1]);
              },
            ),
          );
        },
      ),
    );
  }
}

class _TotalSummaryCard extends StatelessWidget {
  final double total;
  final int count;
  final bool isShipper;

  const _TotalSummaryCard({required this.total, required this.count, required this.isShipper});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color color = isShipper ? AppColors.primaryBlue : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slateLight : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isShipper ? l10n.totalSpentAllTime : l10n.totalEarnedAllTime,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${total.round()} ${l10n.currencyUzs}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color),
              ),
            ],
          ),
          Text('$count', style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  final CargoListingModel listing;

  const _PaymentRow({required this.listing});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final String? completedAt = listing.completedAt;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slateLight : AppColors.white,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${listing.pickup.label} → ${listing.dropoff.label}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  completedAt != null
                      ? DateFormat.yMMMd().format(DateTime.parse(completedAt).toLocal())
                      : cargoTypeLabel(listing.cargoType, l10n),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Text(
            '${listing.price.round()} ${l10n.currencyUzs}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
