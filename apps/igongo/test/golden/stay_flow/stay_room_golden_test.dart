// Golden (screenshot) test for the room choice of a stay (design: "Guest
// Details", room cards), live from the room API. The room types and rules are
// the API's JSON shape, given here so the picture needs no server. The guest
// has not picked the days yet, so the picture shows the prompt to pick them.
// Drawn on a large phone in light and dark mode. Regenerate with
// `flutter test --update-goldens --tags golden test/golden/stay_flow`.

@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:igongo/modules/m67_room_bookings/domain/place.dart' as room_module;
import 'package:igongo/shared/bookings/application/bookings_providers.dart';
import 'package:igongo/shared/bookings/domain/booking_rules.dart';
import 'package:igongo/shared/bookings/domain/offering.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_dates.dart';
import 'package:igongo/shared/bookings/presentation/flow/screens/stay_room_guest_details_screen.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';

import '../../support/open_app.dart';

/// Builds one room type from the API's JSON shape, as the app reads it.
Offering _room(String id, String name, int price, int rooms) => Offering.fromJson({
  'id': id,
  'kind': 'nights',
  'name': name,
  'description': 'A thatched cottage with a private veranda.',
  'price': price,
  'capacity': rooms,
  'slots': <String>[],
  'onDate': null,
  'details': {'bed': 'King bed'},
});

void main() {
  // Step 0: freeze today so the picture does not drift.
  setUp(() => flowNow = () => DateTime(2026, 11, 28, 9));
  tearDown(() => flowNow = DateTime.now);

  // Step 1: the live room types and the deposit rule, as the API sends them.
  final rooms = [
    _room('r1', 'Standard cottage', 180000, 4),
    _room('r2', 'Royal suite', 420000, 2),
  ];
  final rules = BookingRules.fromJson({'depositPercent': 0});

  // The room bookings module's place.
  const place = room_module.place;

  for (final (modeName, mode) in [('light', ThemeMode.light), ('dark', ThemeMode.dark)]) {
    testWidgets('stay room choice on a large phone, $modeName', (tester) async {
      // Step 2: a large phone window, tall enough for the top of the screen.
      usePhoneWindow(tester, width: 430, height: 2400, ratio: 2);
      // Step 3: the live providers are answered with the fixture above.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            offeringsProvider(place).overrideWith((ref) async => rooms),
            bookingRulesProvider(place).overrideWith((ref) async => rules),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: IgongoTheme.light,
            darkTheme: IgongoTheme.dark,
            themeMode: mode,
            home: const StayRoomGuestDetailsScreen(place: place),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Step 4: compare with the approved picture.
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/stay_flow/$modeName/stay_room.png'));
    });
  }
}
