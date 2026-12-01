// Golden (screenshot) test for the spa booking screen (design: "Payment &
// Confirmation"), live from the spa API. The offerings and rules are the API's
// JSON shape, given here so the picture needs no server. Drawn on a large phone
// in light and dark mode. Regenerate with
// `flutter test --update-goldens --tags golden test/golden/spa_flow`.

@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:igongo/modules/m72_spa/domain/place.dart';
import 'package:igongo/shared/bookings/application/bookings_providers.dart';
import 'package:igongo/shared/bookings/domain/booking_rules.dart';
import 'package:igongo/shared/bookings/domain/offering.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_dates.dart';
import 'package:igongo/shared/bookings/presentation/flow/screens/spa_payment_confirmation_screen.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';

import '../../support/open_app.dart';

/// Builds one offering from the API's JSON shape, as the app reads it.
Offering _treatment(String id, String name, int price, List<String> slots) => Offering.fromJson({
  'id': id,
  'kind': 'slot',
  'name': name,
  'description': 'A restorative treatment in the herbal sanctuary.',
  'price': price,
  'capacity': 2,
  'slots': slots,
  'onDate': null,
  'details': {'duration': '60 min'},
});

void main() {
  // Step 0: freeze today so the day strip does not drift.
  setUp(() => flowNow = () => DateTime(2026, 11, 28, 9));
  tearDown(() => flowNow = DateTime.now);

  // Step 1: the live treatments and the deposit rule, as the API sends them.
  final treatments = [
    _treatment('t1', 'Ankole herbal massage', 150000, ['10:00', '12:00', '15:00']),
    _treatment('t2', 'Ghee rub and steam', 220000, ['11:00', '16:00']),
  ];
  final rules = BookingRules.fromJson({'depositPercent': 0});

  for (final (modeName, mode) in [('light', ThemeMode.light), ('dark', ThemeMode.dark)]) {
    testWidgets('spa booking on a large phone, $modeName', (tester) async {
      // Step 2: a large phone window, tall enough for the top of the screen.
      usePhoneWindow(tester, width: 430, height: 2400, ratio: 2);
      // Step 3: the live providers are answered with the fixture above.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            offeringsProvider(place).overrideWith((ref) async => treatments),
            bookingRulesProvider(place).overrideWith((ref) async => rules),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: IgongoTheme.light,
            darkTheme: IgongoTheme.dark,
            themeMode: mode,
            home: const SpaPaymentConfirmationScreen(place: place),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Step 4: compare with the approved picture.
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/spa_flow/$modeName/spa_booking.png'));
    });
  }
}
