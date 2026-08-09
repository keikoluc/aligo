import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// A compact row of cargo metadata — weight, and the real routed
/// pickup→dropoff distance/duration (Mapbox, computed once on the backend
/// when the listing was created — see cargoListingService.computeRoute) —
/// shown on driver-facing load cards. Renders only the pieces that are
/// actually present, since all three are optional.
class CargoMetaRow extends StatelessWidget {
  final double? weightTons;
  final double? routeDistanceKm;
  final double? routeDurationMin;

  const CargoMetaRow({
    super.key,
    this.weightTons,
    this.routeDistanceKm,
    this.routeDurationMin,
  });

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    final List<Widget> chips = [];
    if (weightTons != null) {
      chips.add(
        _MetaChip(
          icon: Icons.scale_outlined,
          text: l10n.tonsValue(weightTons!.toStringAsFixed(1)),
        ),
      );
    }
    if (routeDistanceKm != null) {
      chips.add(
        _MetaChip(
          icon: Icons.route_outlined,
          text: l10n.kmValue(routeDistanceKm!.toStringAsFixed(0)),
        ),
      );
    }
    if (routeDurationMin != null) {
      chips.add(
        _MetaChip(
          icon: Icons.schedule_outlined,
          text: _etaText(l10n, Duration(minutes: routeDurationMin!.round())),
        ),
      );
    }
    if (chips.isEmpty) return const SizedBox.shrink();

    return DefaultTextStyle.merge(
      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      child: Wrap(spacing: 12, runSpacing: 4, children: chips),
    );
  }

  String _etaText(AppLocalizations l10n, Duration eta) {
    final int hours = eta.inHours;
    final int minutes = eta.inMinutes.remainder(60);
    return hours > 0
        ? l10n.etaHoursMinutesValue(hours, minutes)
        : l10n.etaMinutesOnlyValue(minutes);
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }
}
