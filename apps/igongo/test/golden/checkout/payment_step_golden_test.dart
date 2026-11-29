// Golden (screenshot) test for the payment step (checkout step 2), in light
// and dark mode at 390 by 844. The basket and the payment methods are test
// fixtures overridden into the providers; the app reads the live API.
// Regenerate with `flutter test --update-goldens --tags golden test/golden/checkout`.

@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/application/checkout_draft_provider.dart';
import 'package:igongo/modules/m62_food_ordering/domain/dish_line.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/payment/payment_step_screen.dart';
import 'package:igongo/shared/payments/application/payments_providers.dart';
import 'package:igongo/shared/payments/domain/pay_method.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';

void main() {
  // Step 1: a basket with one dish, and the methods the API would list.
  final overrides = [
    checkoutDraftProvider.overrideWith(_FixtureDraft.new),
    payMethodsProvider.overrideWith(
      (ref, place) async => const [
        PayMethod(method: 'mtn_momo', name: 'MTN Mobile Money', kind: 'prompt'),
        PayMethod(method: 'airtel_money', name: 'Airtel Money', kind: 'prompt'),
        PayMethod(method: 'card', name: 'Credit / debit card', kind: 'redirect'),
        PayMethod(method: 'room_folio', name: 'Charge to room folio', kind: 'staff'),
      ],
    ),
  ];

  // Step 2: the two modes, each under the brand theme.
  const modes = {'light': ThemeMode.light, 'dark': ThemeMode.dark};

  for (final MapEntry(key: modeName, value: mode) in modes.entries) {
    testWidgets('payment step on a phone, $modeName', (tester) async {
      // Step 3: a phone window at 390 by 844, one device pixel per design pixel.
      usePhoneWindow(tester, width: 390, height: 844, ratio: 1);
      // Step 4: the screen under the app's theme, with the fixtures in place of the API.
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: IgongoTheme.light,
            darkTheme: IgongoTheme.dark,
            themeMode: mode,
            home: PaymentStepScreen(onChoose: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Step 5: compare with the picture saved for this mode.
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$modeName/checkout_payment_step.png'));
    });
  }
}

/// A test-only checkout draft holding one dish at its price.
class _FixtureDraft extends CheckoutDraftNotifier {
  @override
  CheckoutDraft? build() => const CheckoutDraft(
    outlet: 'kahwa',
    lines: [DishLine(itemId: 'pizza', name: 'Wood-fired Artisanal Pizza', quantity: 1, options: [], unitPrice: 24000)],
  );
}
