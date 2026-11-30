// Golden (screenshot) test for the guest details step of a stay (design: "Guest
// Details", primary guest version), live from the room API. The room type,
// rules and dates are given here in the API's JSON shape, so the picture needs
// no server. Drawn on a large phone in light and dark mode. Regenerate with
// `flutter test --update-goldens --tags golden test/golden/cottage_flow`.

@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:igongo/modules/m67_room_bookings/domain/place.dart' as room_module;
import 'package:igongo/shared/bookings/application/bookings_providers.dart';
import 'package:igongo/shared/bookings/domain/booking_rules.dart';
import 'package:igongo/shared/bookings/domain/booking_selection.dart';
import 'package:igongo/shared/bookings/domain/offering.dart';
import 'package:igongo/shared/bookings/presentation/flow/screens/cottage_guest_details_screen.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';

import '../../support/open_app.dart';

void main() {
  // Step 1: the room reserved, as the API sends it (two rooms, two nights).
  final room = Offering.fromJson({
    'id': 'r1',
    'kind': 'nights',
    'name': 'Standard cottage',
    'description': 'A thatched cottage with a private veranda.',
    'price': 180000,
    'capacity': 4,
    'slots': <String>[],
    'onDate': null,
    'details': {'bed': 'King bed'},
  });
  final rules = BookingRules.fromJson({'depositPercent': 0});
  final dates = BookingSelection(from: DateTime(2026, 12, 3), to: DateTime(2026, 12, 5));
  const place = room_module.place;

  for (final (modeName, mode) in [('light', ThemeMode.light), ('dark', ThemeMode.dark)]) {
    testWidgets('stay guest details on a large phone, $modeName', (tester) async {
      // Step 2: a large phone window, tall enough for the whole step.
      usePhoneWindow(tester, width: 430, height: 2400, ratio: 2);
      // Step 3: the live rules are answered with the fixture above.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [bookingRulesProvider(place).overrideWith((ref) async => rules)],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: IgongoTheme.light,
            darkTheme: IgongoTheme.dark,
            themeMode: mode,
            home: CottageGuestDetailsScreen(place: place, room: room, units: 2, dates: dates),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Step 4: compare with the approved picture.
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/cottage_flow/$modeName/cottage_guest.png'));
    });
  }
}
