// Tests for the no-reservation card: it shows one short call to action to book on WhatsApp,
// and it is hidden until the super admin has set a WhatsApp number.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/bookings/presentation/home/book_on_whatsapp_card.dart';
import 'package:igongo/shared/contact/whatsapp_number.dart';

import '../../../support/pump_component.dart';

void main() {
  bothModes('the no-reservation card asks for a WhatsApp booking', (tester, dark) async {
    // A fixture number (not the hotel's), so the card is shown.
    await pumpComponent(
      tester,
      ProviderScope(
        overrides: [whatsappNumberProvider.overrideWith((ref) async => '256700000000')],
        child: const BookOnWhatsappCard(),
      ),
      dark: dark,
    );
    await tester.pump();
    expect(find.text('No stay yet? Make a reservation on WhatsApp.'), findsOneWidget);
    expect(find.bySemanticsLabel('WhatsApp'), findsOneWidget);
  });

  bothModes('the no-reservation card is hidden when no WhatsApp number is set', (tester, dark) async {
    await pumpComponent(
      tester,
      ProviderScope(
        overrides: [whatsappNumberProvider.overrideWith((ref) async => null)],
        child: const BookOnWhatsappCard(),
      ),
      dark: dark,
    );
    await tester.pump();
    expect(find.text('No stay yet? Make a reservation on WhatsApp.'), findsNothing);
  });
}
