// Golden (screenshot) tests for the checkout steps: location, payment, review
// and the live tracker, each drawn on a large phone in light and dark mode with
// fake live data (no network). Regenerate with
// `flutter test --update-goldens --tags golden test/golden/checkout`.
@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/order_tracking/order_tracking_screen.dart';

import '../../support/checkout_fakes.dart';
import '../../support/load_fonts.dart';

void main() {
  setUpAll(loadAppFonts);

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('location step, $mode', (tester) async {
      final api = CheckoutFakeApi(payment: 'later', placed: [], paid: []).client;
      await pumpCheckout(tester, api, dark: dark);
      await tester.tap(find.text('Takeaway'));
      await settleCheckout(tester);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/location_$mode.png'));
    }, tags: ['golden']);

    testWidgets('payment step, $mode', (tester) async {
      final api = CheckoutFakeApi(payment: 'before', placed: [], paid: []).client;
      await pumpCheckout(tester, api, dark: dark);
      await tester.tap(find.text('Takeaway'));
      await settleCheckout(tester);
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await settleCheckout(tester);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/payment_$mode.png'));
    }, tags: ['golden']);

    testWidgets('review step, $mode', (tester) async {
      final api = CheckoutFakeApi(payment: 'later', placed: [], paid: []).client;
      await pumpCheckout(tester, api, dark: dark);
      await tester.tap(find.text('Takeaway'));
      await settleCheckout(tester);
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await settleCheckout(tester);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/review_$mode.png'));
    }, tags: ['golden']);

    testWidgets('live tracker for a delivery on the way, $mode', (tester) async {
      final seeded = {
        'id': 'ord_1',
        'number': 'F-0001',
        'outlet': 'restaurant',
        'type': 'delivery',
        'status': 'on_the_way',
        'lines': [
          {'name': 'Rolex', 'quantity': 1, 'lineTotal': 5000},
        ],
        'total': 8000,
        'paid': 8000,
        'readyAt': '2026-11-29T12:00:00.000Z',
      };
      final api = CheckoutFakeApi(payment: 'later', placed: [], paid: [], seeded: seeded).client;
      await pumpCheckout(tester, api, dark: dark, home: const OrderTrackingScreen(orderId: 'ord_1'));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/tracker_$mode.png'));
    }, tags: ['golden']);
  }
}
