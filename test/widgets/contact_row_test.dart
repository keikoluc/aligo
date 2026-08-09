import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aligo/l10n/app_localizations.dart';
import 'package:aligo/models/cargo_listing_model.dart';
import 'package:aligo/widgets/contact_row.dart';

void main() {
  Future<void> pump(WidgetTester tester, ContactInfo contact) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ContactRow(
            icon: Icons.person_outline,
            contact: contact,
            fallbackName: 'Fallback',
          ),
        ),
      ),
    );
  }

  testWidgets('offers a call button when a phone number is present', (tester) async {
    await pump(
      tester,
      const ContactInfo(fullName: 'Jasur Karimov', phone: '+998901234567'),
    );
    expect(find.byIcon(Icons.call), findsOneWidget);
    expect(find.textContaining('Jasur Karimov'), findsOneWidget);
    expect(find.textContaining('+998901234567'), findsOneWidget);
  });

  testWidgets('has no call button when the phone number is missing', (tester) async {
    await pump(tester, const ContactInfo(fullName: 'Jasur Karimov', phone: null));
    expect(find.byIcon(Icons.call), findsNothing);
  });

  testWidgets('falls back to fallbackName when fullName is missing', (tester) async {
    await pump(tester, const ContactInfo(phone: '+998901234567'));
    expect(find.textContaining('Fallback'), findsOneWidget);
  });

  testWidgets('offers a second call button for an additional contact phone', (tester) async {
    await pump(
      tester,
      const ContactInfo(
        fullName: 'Jasur Karimov',
        phone: '+998901234567',
        phone2: '+998907654321',
      ),
    );
    expect(find.byIcon(Icons.call), findsOneWidget);
    expect(find.byIcon(Icons.phone_forwarded_outlined), findsOneWidget);
  });

  testWidgets('has no second call button when there is no additional contact phone', (
    tester,
  ) async {
    await pump(
      tester,
      const ContactInfo(fullName: 'Jasur Karimov', phone: '+998901234567'),
    );
    expect(find.byIcon(Icons.phone_forwarded_outlined), findsNothing);
  });
}
