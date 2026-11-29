// The checkout steps as a signed-in guest, with fake live data: a mock HTTP
// client returns the same JSON shapes the food, payment and delivery APIs send.
// Each test starts on the location step with a cart holding one dish, then walks
// Location -> (Payment) -> Review -> Place your order -> the live tracker.
// Nothing reaches the network or the server.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/checkout_fakes.dart';

/// Taps [finder] after scrolling it into view.
Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(finder);
  await settleCheckout(tester);
}

/// Stops the tracker's timer by taking the screen away at the end of a test.
Future<void> _leave(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

void main() {
  for (final type in [
    ('Takeaway', 'takeaway'),
    ('Room service', 'room_service'),
  ]) {
    testWidgets('${type.$1}: Order now goes location -> review -> tracker, with the order placed', (tester) async {
      final placed = <Map<String, dynamic>>[];
      final api = CheckoutFakeApi(payment: 'later', placed: placed, paid: []).client;
      await pumpCheckout(tester, api);
      // Step 1: choose the order type (room service also needs the room).
      await _tap(tester, find.text(type.$1));
      if (type.$2 == 'room_service') {
        await tester.enterText(find.widgetWithText(TextField, 'Room number'), '12');
        await settleCheckout(tester);
      }
      // Step 2: Continue goes to the review (no payment step when the rule says pay later).
      await _tap(tester, find.text('Continue'));
      expect(find.text('Review & place order'.toUpperCase()), findsOneWidget);
      expect(find.text('Rolex'), findsWidgets);
      // Step 3: place the order.
      await _tap(tester, find.textContaining('Place your order'));
      // Step 4: the live tracker shows the real order number.
      expect(find.text('Order Tracking'), findsOneWidget);
      expect(find.text('Order F-0001'), findsOneWidget);
      expect(placed.single['type'], type.$2);
      expect(placed.single['requestKey'], isNotNull);
      await _leave(tester);
    });
  }

  testWidgets('a pre-order without a time cannot continue; it says what is missing', (tester) async {
    final api = CheckoutFakeApi(payment: 'later', placed: [], paid: []).client;
    await pumpCheckout(tester, api);
    await _tap(tester, find.text('Pre-order (I\'m coming)'));
    await _tap(tester, find.text('Continue'));
    expect(find.text('Choose when you are coming.'), findsOneWidget);
    await _leave(tester);
  });

  testWidgets('pay-first rules: the payment step comes before review and the chosen method pays the order', (tester) async {
    final placed = <Map<String, dynamic>>[];
    final paid = <Map<String, dynamic>>[];
    final api = CheckoutFakeApi(payment: 'before', placed: placed, paid: paid).client;
    await pumpCheckout(tester, api);
    await _tap(tester, find.text('Takeaway'));
    await _tap(tester, find.text('Continue'));
    // Step 2: the payment step lists the methods; mobile money asks for the phone.
    expect(find.text('Select payment channel'), findsOneWidget);
    await _tap(tester, find.text('MTN Mobile Money'));
    await tester.enterText(find.widgetWithText(TextField, 'Phone number that will pay'), '0770000000');
    await settleCheckout(tester);
    await _tap(tester, find.text('Continue to review'));
    // Step 3: placing the order pays it with the chosen method.
    await _tap(tester, find.textContaining('Place your order'));
    expect(paid.single['method'], 'mtn_momo');
    expect(paid.single['phone'], '0770000000');
    expect(find.text('Order F-0001'), findsOneWidget);
    await _leave(tester);
  });
}
