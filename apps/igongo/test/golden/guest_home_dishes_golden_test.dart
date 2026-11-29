// Golden (screenshot) tests for the "From Our Hearth" grid on the guest home: two
// dishes per row, two rows, at most four cards. Compared pixel by pixel with the
// images in test/golden/goldens/guest_home/, in light and dark mode. Update with:
//
//     flutter test --update-goldens test/golden/guest_home_dishes_golden_test.dart
//
// The menu and the session are faked here, so the screenshots never change and no
// API is called. The fixture dishes are test data only; the app never shows them.

@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/app/igongo_app.dart';
import 'package:igongo/modules/m00_app_shell/presentation/role_home/guest/guest_dish_tile.dart';
import 'package:igongo/modules/m62_food_ordering/application/orders_providers.dart';
import 'package:igongo/modules/m62_food_ordering/data/orders_api.dart';
import 'package:igongo/modules/m62_food_ordering/domain/delivery_zone.dart';
import 'package:igongo/modules/m62_food_ordering/domain/item_stars.dart';
import 'package:igongo/modules/m62_food_ordering/domain/menu_item.dart';
import 'package:igongo/modules/m62_food_ordering/domain/order.dart';
import 'package:igongo/modules/m62_food_ordering/domain/outlet.dart';
import 'package:igongo/shared/api/api_client.dart';
import 'package:igongo/shared/preferences/text_size.dart';
import 'package:igongo/shared/session/session_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../support/guest_session.dart';
import '../support/home_content_fixture.dart';
import '../support/open_app.dart';

/// Fixture dishes: five, so the test can check that the home shows only four.
final _dishes = [
  for (var i = 1; i <= 5; i++)
    MenuItem(
      id: 'fixture-$i',
      section: 'Test',
      name: 'Fixture dish $i',
      price: 10000 * i,
      available: true,
      options: const [],
      allergens: const [],
      description: 'A test dish $i',
    ),
];

/// A food API with one outlet whose menu is the first [_count] fixture dishes; no real calls.
class _FixtureApi extends OrdersApi {
  _FixtureApi(this._count) : super(ApiClient(baseUrl: 'http://invalid.test', token: () => null));

  /// How many fixture dishes the menu holds.
  final int _count;

  @override
  Future<List<Outlet>> outlets() async => const [Outlet(key: 'restaurant', name: 'Restaurant')];

  @override
  Future<List<MenuItem>> menu(String outlet) async => _dishes.take(_count).toList();

  @override
  Future<List<Order>> mine() async => const [];

  @override
  Future<Map<String, ItemStars>> stars() async => const {};

  @override
  Future<List<DeliveryZone>> zones() async => const [];
}

/// Opens the guest home with [count] fixture dishes and scrolls down to the dish cards.
Future<void> _openHome(
  WidgetTester tester, {
  required int count,
  required ThemeMode mode,
  TextSize size = TextSize.standard,
}) async {
  usePhoneWindow(tester, ratio: 2);
  await openApp(
    tester,
    '/home',
    mode: mode,
    size: size,
    preview: false,
    overrides: [
      sessionProvider.overrideWith(FakeGuestSession.new),
      ordersApiProvider.overrideWithValue(_FixtureApi(count)),
      homeContentFixture(),
    ],
  );
  // Step 1: let the outlet and its menu load: pump in small steps until the dishes are in the tree
  // (the app has looping animations, so pumpAndSettle would never return).
  for (var i = 0; i < 50 && find.byType(Scrollable).evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  // Step 2: the quick actions push the dish grid below the fold, so drag the page down
  // in steps until the first dish card is built.
  for (var i = 0; i < 40 && find.byType(GuestDishTile).evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 100));
  }
  // Step 3: move the grid up off the bottom bar, so the names and prices show in the picture.
  await tester.drag(find.byType(Scrollable).first, const Offset(0, -350));
  // Step 4: a few frames for the cards to settle at their final place.
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  // The two modes every image is made in.
  const modes = {'light': ThemeMode.light, 'dark': ThemeMode.dark};

  // Every text size the guest can pick: the four-card grid must not overflow on any of them.
  for (final size in TextSize.values) {
    testWidgets('four cards fit at ${size.name} text size, no overflow', (tester) async {
      await _openHome(tester, count: 5, mode: ThemeMode.light, size: size);
      // Step 1: any overflow or layout error would be reported here.
      expect(tester.takeException(), isNull);
      expect(find.byType(GuestDishTile), findsNWidgets(4));
    });
  }

  for (final MapEntry(key: modeName, value: mode) in modes.entries) {
    group(modeName, () {
      testWidgets('five dishes show four cards, two by two', (tester) async {
        await _openHome(tester, count: 5, mode: mode);
        // Step 1: the grid holds at most four cards.
        expect(find.byType(GuestDishTile), findsNWidgets(4));
        await expectLater(find.byType(IgongoApp), matchesGoldenFile('goldens/guest_home/$modeName/dishes_four.png'));
      });

      testWidgets('three dishes show two rows, the second with one card', (tester) async {
        await _openHome(tester, count: 3, mode: mode);
        // Step 1: three real cards, and no empty card in the grid.
        expect(find.byType(GuestDishTile), findsNWidgets(3));
        await expectLater(find.byType(IgongoApp), matchesGoldenFile('goldens/guest_home/$modeName/dishes_three.png'));
      });

      testWidgets('one dish shows one card in the first row', (tester) async {
        await _openHome(tester, count: 1, mode: mode);
        // Step 1: one card, the rest of the grid left empty.
        expect(find.byType(GuestDishTile), findsOneWidget);
        await expectLater(find.byType(IgongoApp), matchesGoldenFile('goldens/guest_home/$modeName/dishes_one.png'));
      });
    });
  }
}
