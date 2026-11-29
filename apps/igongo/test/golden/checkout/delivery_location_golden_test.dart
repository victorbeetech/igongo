// Golden (screenshot) test for the delivery location step (checkout step 1),
// in light and dark mode at 390 by 844. The places and zones are test
// fixtures overridden into the providers; the app itself reads the live API.
// Regenerate with `flutter test --update-goldens --tags golden test/golden/checkout`.

@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/application/checkout_draft_provider.dart';
import 'package:igongo/modules/m62_food_ordering/application/orders_providers.dart';
import 'package:igongo/modules/m62_food_ordering/application/saved_pin_providers.dart';
import 'package:igongo/modules/m62_food_ordering/domain/dish_line.dart';
import 'package:igongo/modules/m62_food_ordering/domain/delivery_pin.dart';
import 'package:igongo/modules/m62_food_ordering/domain/delivery_zone.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/delivery_location/delivery_location_screen.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';

void main() {
  // Step 1: a checkout draft with one dish, so the total reads as a real order.
  final draftOverride = checkoutDraftProvider.overrideWith(_FixtureDraft.new);

  // Step 2: a saved place plus two zones, as the live API would send them.
  final overrides = [
    draftOverride,
    savedPinProvider.overrideWith(
      (ref) async => const DeliveryPin(label: 'Chalet 14 - Mugore Wing', zone: 'mugore', lat: -0.6, lng: 30.6),
    ),
    zonesProvider.overrideWith(
      (ref) async => const [
        DeliveryZone(zone: 'biharwe', name: 'Biharwe Trading Hub', fee: 5000, minutes: 30),
        DeliveryZone(zone: 'gardens', name: 'Gardens', fee: 0, minutes: 25),
      ],
    ),
  ];

  // Step 3: the two modes, each under the brand theme.
  const modes = {'light': ThemeMode.light, 'dark': ThemeMode.dark};

  for (final MapEntry(key: modeName, value: mode) in modes.entries) {
    testWidgets('delivery location on a phone, $modeName', (tester) async {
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
            home: DeliveryLocationScreen(onDeliver: (_) {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Step 5: compare with the picture saved for this mode.
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/$modeName/checkout_delivery_location.png'),
      );
    });
  }
}

/// A test-only checkout draft holding one dish at its price, so the bottom bar shows an order.
class _FixtureDraft extends CheckoutDraftNotifier {
  @override
  CheckoutDraft? build() => const CheckoutDraft(
    outlet: 'kahwa',
    lines: [DishLine(itemId: 'pizza', name: 'Wood-fired Artisanal Pizza', quantity: 1, options: [], unitPrice: 24000)],
  );
}
