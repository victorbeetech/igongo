// Golden (screenshot) tests for the review and place-order step (checkout step
// 3) and the live order tracker, in light and dark mode at 390 by 844. The
// order, the choices and the tracking are test fixtures overridden into the
// providers; the app itself reads the live API.
// Regenerate with `flutter test --update-goldens --tags golden test/golden/checkout`.

@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/application/checkout_draft_provider.dart';
import 'package:igongo/modules/m62_food_ordering/application/checkout_form_provider.dart';
import 'package:igongo/modules/m62_food_ordering/domain/checkout_form.dart';
import 'package:igongo/modules/m62_food_ordering/application/orders_providers.dart';
import 'package:igongo/modules/m62_food_ordering/domain/delivery_choice.dart';
import 'package:igongo/modules/m62_food_ordering/domain/delivery_track.dart';
import 'package:igongo/modules/m62_food_ordering/domain/dish_line.dart';
import 'package:igongo/modules/m62_food_ordering/domain/order_quote.dart';
import 'package:igongo/modules/m62_food_ordering/domain/payment_choice.dart';
import 'package:igongo/modules/m62_food_ordering/domain/track_order.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/order_tracking/live_tracker_screen.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/review/review_order_screen.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';

void main() {
  // Step 1: a checkout draft with one dish, so the review shows a real order.
  final draftOverride = checkoutDraftProvider.overrideWith(_FixtureDraft.new);
  // The review reads the form (a delivery with a place and a payment) and the server's quote, both fixed here.
  final reviewFormOverride = checkoutFormProvider.overrideWith(_FixtureForm.new);
  final reviewQuoteOverride = checkoutQuoteProvider.overrideWith(_FixtureQuote.new);

  // Step 2: the tracker's delivery, as the live tracking API would send it.
  final trackOverride = trackProvider.overrideWith(
    (ref, orderId) async => const DeliveryTrack(
      status: 'On the way',
      code: '4821',
      minutes: 20,
      riderName: 'Asiimwe',
      order: TrackOrder(
        lines: [TrackOrderLine(name: 'Wood-fired Artisanal Pizza', quantity: 1, lineTotal: 24000, options: [])],
        total: 24000,
        paid: 24000,
        paidBy: 'mtn_momo',
        room: '14',
        notes: 'Leave at the door',
        receiptId: 'pay_test_1',
      ),
    ),
  );

  // Step 3: the two modes, each under the brand theme.
  const modes = {'light': ThemeMode.light, 'dark': ThemeMode.dark};

  for (final MapEntry(key: modeName, value: mode) in modes.entries) {
    testWidgets('review and place order on a phone, $modeName', (tester) async {
      // Step 4: a phone window at 390 by 844, one device pixel per design pixel.
      usePhoneWindow(tester, width: 390, height: 844, ratio: 1);
      // Step 5: the review with a delivery place and a payment choice, under the app's theme.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [draftOverride, reviewFormOverride, reviewQuoteOverride],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: IgongoTheme.light,
            darkTheme: IgongoTheme.dark,
            themeMode: mode,
            home: const ReviewOrderScreen(payLater: false),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Step 6: compare with the picture saved for this mode.
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$modeName/checkout_review_order.png'));
    });

    testWidgets('live tracker on a phone, $modeName', (tester) async {
      usePhoneWindow(tester, width: 390, height: 844, ratio: 1);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [trackOverride],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: IgongoTheme.light,
            darkTheme: IgongoTheme.dark,
            themeMode: mode,
            home: const LiveTrackerScreen(orderId: 'ord_test_1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$modeName/checkout_live_tracker.png'));
    });
  }
}

/// The draft the review shows: one pizza at its price.
const _fixtureDraft = CheckoutDraft(
  outlet: 'kahwa',
  lines: [DishLine(itemId: 'pizza', name: 'Wood-fired Artisanal Pizza', quantity: 1, options: [], unitPrice: 24000)],
);

/// A test-only checkout draft holding the same pizza, so the provider and the review agree.
class _FixtureDraft extends CheckoutDraftNotifier {
  @override
  CheckoutDraft? build() => _fixtureDraft;
}

/// The checkout form for the review picture: a delivery to a place, paid with MTN MoMo.
class _FixtureForm extends CheckoutFormNotifier {
  @override
  CheckoutForm build() => const CheckoutForm(
    type: 'delivery',
    delivery: DeliveryChoice(zone: 'biharwe', place: 'Chalet 14 - Mugore Wing'),
    payment: PaymentChoice(method: 'mtn_momo', phone: '0770000000'),
    paymentLabel: 'MTN MoMo',
  );
}

/// The server's quote for the review picture: a delivery priced at the fixture draft's subtotal.
class _FixtureQuote extends CheckoutQuoteNotifier {
  @override
  OrderQuote? build() => const OrderQuote(subtotal: 24000, discount: 0, deliveryFee: 0, total: 24000, tax: 3661, readyAt: '');
}
