import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/format/dashboard_scoring.dart';
import '../../core/format/eta_estimator.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cargo_listing_model.dart';
import 'ai_match_badge.dart';
import 'pressable_scale.dart';

/// Compact summary card for a cargo listing on the Home dashboard — used
/// for both the "nearby cargo" and "urgent cargo" sections. Urgent cards
/// get a red gradient and a live countdown to the real `pickupDeadline`
/// field the API already returns.
class CargoListingCard extends StatefulWidget {
  final CargoListingModel listing;
  final bool urgent;

  const CargoListingCard({super.key, required this.listing, this.urgent = false});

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
      child: Container(
        width: 220,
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
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (urgent)
                  const Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: Icon(Icons.bolt, size: 16, color: Colors.red),
                  ),
                Expanded(
                  child: Text(
                    '${listing.pickup.label} → ${listing.dropoff.label}',
                    style: textTheme.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (listing.recommended) AiMatchBadge(percent: match, compact: true),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.priceValue(listing.price.round().toString()),
              style: textTheme.titleMedium?.copyWith(color: AppColors.primaryBlue),
            ),
            const SizedBox(height: 4),
            if (listing.weightTons != null)
              Text(l10n.tonsValue(listing.weightTons!.toStringAsFixed(1)), style: textTheme.bodySmall),
            const SizedBox(height: 4),
            if (listing.distanceKm != null)
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 14),
                  const SizedBox(width: 2),
                  Text(l10n.kmValue(listing.distanceKm!.toStringAsFixed(1)), style: textTheme.bodySmall),
                  const SizedBox(width: 6),
                  const Icon(Icons.schedule, size: 14),
                  const SizedBox(width: 2),
                  Text(_etaText(l10n, eta!), style: textTheme.bodySmall),
                ],
              ),
            if (urgent && listing.pickupDeadline != null) ...[
              const SizedBox(height: 6),
              _CountdownChip(deadline: DateTime.parse(listing.pickupDeadline!)),
            ],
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
