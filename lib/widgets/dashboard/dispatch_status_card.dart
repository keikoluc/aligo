import 'package:flutter/material.dart';

import '../../core/network/api_exception.dart';
import '../../core/network/cargo_api.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import 'pressable_scale.dart';

/// Replaces SearchHero as the dashboard's centerpiece: "What is ALIGO
/// currently doing for me?" instead of a search box. Self-contained —
/// fetches its own data (the shipper's active auto-dispatch listing, or
/// the driver's pending system-sent offers) independent of the rest of
/// the dashboard payload, since neither of those live in DashboardHomeModel.
class DispatchStatusCard extends StatefulWidget {
  final String token;
  final bool isShipper;
  final VoidCallback onBrowseManually;

  const DispatchStatusCard({
    super.key,
    required this.token,
    required this.isShipper,
    required this.onBrowseManually,
  });

  @override
  State<DispatchStatusCard> createState() => _DispatchStatusCardState();
}

class _DispatchStatusCardState extends State<DispatchStatusCard> {
  final _cargoApi = CargoApi();
  late Future<_DispatchCardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_DispatchCardData> _load() async {
    if (widget.isShipper) {
      final mine = await _cargoApi.fetchMine(widget.token);
      // Most recent listing still actively being auto-dispatched — once
      // matched/exhausted/completed it stops being "what is ALIGO doing
      // right now" and belongs to the normal My Shipments list instead.
      CargoListingModel? active;
      for (final listing in mine) {
        if (listing.isAutoDispatch &&
            listing.status == CargoListingStatus.open &&
            (listing.dispatchStatus == 'searching' ||
                listing.dispatchStatus == 'offer_sent')) {
          active = listing;
          break;
        }
      }
      DispatchStatus? status;
      if (active != null) {
        status = await _cargoApi.fetchDispatchStatus(widget.token, active.id);
      }
      return _DispatchCardData(activeListing: active, dispatchStatus: status);
    }
    final offers = await _cargoApi.fetchMyOffers(widget.token);
    return _DispatchCardData(pendingOffers: offers);
  }

  void _refresh() {
    setState(() => _future = _load());
  }

  Future<void> _respondToOffer(PendingOffer offer, bool accept) async {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    try {
      if (accept) {
        await _cargoApi.acceptOffer(widget.token, offer.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.offerAcceptedMessage)),
        );
      } else {
        await _cargoApi.declineOffer(widget.token, offer.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.offerDeclinedMessage)),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return FutureBuilder<_DispatchCardData>(
      future: _future,
      builder: (context, snapshot) {
        final bool isLoading = snapshot.connectionState != ConnectionState.done;
        final data = snapshot.data;

        return Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.white,
            borderRadius: BorderRadius.circular(AppRadius.xxl),
            border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.12)),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 6)),
              BoxShadow(
                color: AppColors.primaryBlue.withValues(alpha: 0.10),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: AppColors.primaryBlue, size: 22),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      _titleFor(l10n, data),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (isLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _bodyFor(l10n, data),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              if (!widget.isShipper && (data?.pendingOffers.isNotEmpty ?? false)) ...[
                const SizedBox(height: AppSpacing.md),
                for (final offer in data!.pendingOffers)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _OfferRow(
                      offer: offer,
                      onAccept: () => _respondToOffer(offer, true),
                      onDecline: () => _respondToOffer(offer, false),
                    ),
                  ),
              ],
              const SizedBox(height: AppSpacing.md),
              PressableScale(
                onTap: widget.onBrowseManually,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.browseManuallyLabel,
                      style: const TextStyle(
                        color: AppColors.primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward, size: 16, color: AppColors.primaryBlue),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _titleFor(AppLocalizations l10n, _DispatchCardData? data) {
    if (widget.isShipper) {
      final status = data?.dispatchStatus?.dispatchStatus;
      switch (status) {
        case 'searching':
          return l10n.dispatchStatusSearchingTitle;
        case 'offer_sent':
          return l10n.dispatchStatusOfferSentTitle;
        case 'exhausted':
          return l10n.dispatchStatusExhaustedTitle;
      }
      return l10n.aligoTagline;
    }
    if (data?.pendingOffers.isNotEmpty ?? false) return l10n.newOfferTitle;
    return l10n.aligoTagline;
  }

  String _bodyFor(AppLocalizations l10n, _DispatchCardData? data) {
    if (widget.isShipper) {
      final status = data?.dispatchStatus;
      switch (status?.dispatchStatus) {
        case 'searching':
          return l10n.dispatchStatusSearchingBody;
        case 'offer_sent':
          return l10n.dispatchStatusOfferSentBody(status?.driversAnalyzed ?? 0);
        case 'exhausted':
          return l10n.dispatchStatusExhaustedBody;
      }
      return l10n.aligoTaglineSub;
    }
    if (data?.pendingOffers.isNotEmpty ?? false) return l10n.pendingOffersLabel;
    return l10n.aligoTaglineSub;
  }
}

class _DispatchCardData {
  final CargoListingModel? activeListing;
  final DispatchStatus? dispatchStatus;
  final List<PendingOffer> pendingOffers;

  const _DispatchCardData({
    this.activeListing,
    this.dispatchStatus,
    this.pendingOffers = const [],
  });
}

class _OfferRow extends StatelessWidget {
  final PendingOffer offer;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _OfferRow({required this.offer, required this.onAccept, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final int matchPercent = (offer.matchScore * 100).round();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.slateLight : AppColors.offWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${offer.pickupLabel} → ${offer.dropoffLabel}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${l10n.offerMatchLabel}: $matchPercent%',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.redAccent),
            onPressed: onDecline,
            tooltip: l10n.offerDeclineButton,
          ),
          IconButton(
            icon: const Icon(Icons.check_circle, color: Colors.green),
            onPressed: onAccept,
            tooltip: l10n.offerAcceptButton,
          ),
        ],
      ),
    );
  }
}
