// Tests for the no-reservation card: it shows one short call to action to book on WhatsApp.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/bookings/presentation/home/book_on_whatsapp_card.dart';

import '../../../support/public_settings_fixture.dart';

import '../../../support/pump_component.dart';

void main() {
  bothModes('the no-reservation card asks for a WhatsApp booking', (tester, dark) async {
    await pumpComponent(
      tester,
      ProviderScope(overrides: [publicSettingsFixture()], child: const BookOnWhatsappCard()),
      dark: dark,
    );
    expect(find.textContaining('Make a reservation on WhatsApp.'), findsOneWidget);
    expect(find.bySemanticsLabel('WhatsApp'), findsOneWidget);
  });

  bothModes('the no-reservation card is hidden until the super admin sets a WhatsApp number', (tester, dark) async {
    await pumpComponent(
      tester,
      ProviderScope(overrides: [publicSettingsFixture(emptyPublicSettings)], child: const BookOnWhatsappCard()),
      dark: dark,
    );
    expect(find.text('No stay yet? Make a reservation on WhatsApp.'), findsNothing);
  });
}
