import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format/dashboard_scoring.dart';
import '../../core/format/eta_estimator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import 'ai_match_badge.dart';
import 'cargo_details_sheet.dart';
import 'pressable_scale.dart';

/// Compact summary card for a cargo listing on the Home dashboard — used
/// for both the "nearby cargo" and "urgent cargo" sections. Urgent cards
/// get a red gradient and a live countdown to the real `pickupDeadline`
/// field the API already returns. Tapping the card (or its "Batafsil"
/// button) opens the full-detail bottom sheet, where a driver can accept
/// the load directly (see [canAccept]) — this preview card itself never
/// skips straight to accepting, so a mis-tap doesn't commit to a load.
class CargoListingCard extends StatefulWidget {
  final CargoListingModel listing;
  final bool urgent;
  final String token;
  final bool canAccept;
  final VoidCallback? onAccepted;

  const CargoListingCard({
    super.key,
    required this.listing,
    required this.token,
    this.urgent = false,
    this.canAccept = false,
    this.onAccepted,
  });

  @override
  State<CargoListingCard> createState() => _CargoListingCardState();
}

class _CargoListingCardState extends State<CargoListingCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.urgent && widget.listing.pickupDeadline != null) {
      _timer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _openDetails() => showCargoDetailsSheet(
    context,
    widget.listing,
    token: widget.token,
    canAccept: widget.canAccept,
    onAccepted: widget.onAccepted,
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final CargoListingModel listing = widget.listing;
    final bool urgent = widget.urgent;
    final Color accent = urgent ? scheme.error : Theme.of(context).colorScheme.outline;

    final Duration? eta = listing.distanceKm != null ? estimateTravelTime(listing.distanceKm!) : null;
    final int match = aiMatchPercent(
      distanceKm: listing.distanceKm ?? 20,
      ratingAvg: null,
      recommended: listing.recommended,
    );

    return PressableScale(
      onTap: _openDetails,
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          gradient: urgent
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [scheme.error.withValues(alpha: 0.10), scheme.error.withValues(alpha: 0.02)],
                )
              : null,
          color: urgent ? null : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: accent.withValues(alpha: urgent ? 1 : 0.5)),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (urgent)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: scheme.error,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt, size: 12, color: Colors.white),
                      ],
                    ),
                  ),
                Expanded(
                  child: Text(
                    l10n.priceValue(listing.price.round().toString()),
                    style: textTheme.titleMedium?.copyWith(color: AppColors.primaryBlue),
                  ),
                ),
                if (listing.recommended) AiMatchBadge(percent: match, compact: true),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _RouteIndicator(pickup: listing.pickup.label, dropoff: listing.dropoff.label),
            const SizedBox(height: AppSpacing.sm),
            // Wrap, not Row — a long distance/duration combination (a
            // cross-country haul, say) doesn't reliably fit this card's
            // 240px width on one line; Row just clipped/overflowed it
            // instead of wrapping to a second line like this does.
            Wrap(
              spacing: 6,
              runSpacing: 2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (listing.weightTons != null)
                  Text(l10n.tonsValue(listing.weightTons!.toStringAsFixed(1)), style: textTheme.bodySmall),
                if (listing.weightTons != null && listing.distanceKm != null)
                  Text('·', style: textTheme.bodySmall),
                if (listing.distanceKm != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14),
                      const SizedBox(width: 2),
                      Text(l10n.kmValue(listing.distanceKm!.toStringAsFixed(1)), style: textTheme.bodySmall),
                    ],
                  ),
                if (listing.distanceKm != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.schedule, size: 14),
                      const SizedBox(width: 2),
                      Text(_etaText(l10n, eta!), style: textTheme.bodySmall),
                    ],
                  ),
              ],
            ),
            if (urgent && listing.pickupDeadline != null) ...[
              const SizedBox(height: 6),
              _CountdownChip(deadline: DateTime.parse(listing.pickupDeadline!)),
            ],
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(36),
                  foregroundColor: AppColors.primaryBlue,
                  side: BorderSide(color: AppColors.primaryBlue.withValues(alpha: 0.4)),
                  textStyle: textTheme.labelMedium,
                ),
                onPressed: _openDetails,
                child: Text(l10n.detailsButton),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _etaText(AppLocalizations l10n, Duration eta) {
    final int hours = eta.inHours;
    final int minutes = eta.inMinutes.remainder(60);
    return hours > 0 ? l10n.etaHoursMinutesValue(hours, minutes) : l10n.etaMinutesOnlyValue(minutes);
  }
}

/// Origin → destination line with a dotted route track between two pin
/// icons, replacing the old plain "A → B" text truncated on one line.
class _RouteIndicator extends StatelessWidget {
  final String pickup;
  final String dropoff;

  const _RouteIndicator({required this.pickup, required this.dropoff});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.trip_origin, size: 10, color: AppColors.primaryBlue),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Container(height: 2, color: AppColors.primaryBlue.withValues(alpha: 0.25)),
              ),
            ),
            const Icon(Icons.location_on, size: 14, color: AppColors.primaryBlue),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(pickup, style: textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_forward, size: 10, color: AppColors.primaryBlue),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                dropoff,
                style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CountdownChip extends StatelessWidget {
  final DateTime deadline;

  const _CountdownChip({required this.deadline});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final Duration? remaining = timeUntil(deadline);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.error,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        remaining == null
            ? l10n.countdownOverdue
            : remaining.inHours > 0
            ? l10n.countdownHoursMinutesValue(remaining.inHours, remaining.inMinutes.remainder(60))
            : l10n.countdownMinutesOnlyValue(remaining.inMinutes),
        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
