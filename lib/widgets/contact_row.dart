import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/cargo_listing_model.dart';

/// A matched party's contact line (name · phone · rating), with a
/// tap-to-call action for each phone number present — mirrors the "Call"
/// button [NearbyDriverCard] already has for the dashboard's driver-search
/// flow; this is the same affordance for shipper↔driver contact once a
/// listing is matched, which previously showed the number as plain,
/// uncallable text. A second call button appears when the shipper set an
/// additional contact number for this specific listing (see
/// PostListingScreen's "Qo'shimcha raqam").
class ContactRow extends StatelessWidget {
  final IconData icon;
  final ContactInfo contact;
  final String fallbackName;
  final TextStyle? style;

  const ContactRow({
    super.key,
    required this.icon,
    required this.contact,
    required this.fallbackName,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String? phone = contact.phone;
    final String? phone2 = contact.phone2;

    return Row(
      children: [
        Icon(icon, size: 16, color: scheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '${contact.fullName ?? fallbackName} · ${phone ?? ''}'
            '${contact.ratingAvg != null ? ' · ★${contact.ratingAvg!.toStringAsFixed(1)}' : ''}',
            style: style,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (phone != null)
          IconButton(
            icon: const Icon(Icons.call, size: 18),
            color: scheme.primary,
            visualDensity: VisualDensity.compact,
            tooltip: phone,
            onPressed: () => launchUrl(Uri.parse('tel:$phone')),
          ),
        if (phone2 != null)
          IconButton(
            icon: const Icon(Icons.phone_forwarded_outlined, size: 18),
            color: scheme.primary,
            visualDensity: VisualDensity.compact,
            tooltip: '${l10n.contactPhone2Label}: $phone2',
            onPressed: () => launchUrl(Uri.parse('tel:$phone2')),
          ),
      ],
    );
  }
}
