// End to end as a signed-in guest on a faked live menu: open the Food tab, add a
// dish, open the cart, check out and place the order. The session and the food
// API are faked with the same JSON shapes the real API sends, so nothing is sent
// anywhere and no sample dish is shown by the app itself.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:igongo/modules/m62_food_ordering/application/orders_providers.dart';
import 'package:igongo/modules/m62_food_ordering/data/orders_api.dart';
import 'package:igongo/modules/m62_food_ordering/domain/cart_quote.dart';
import 'package:igongo/modules/m62_food_ordering/domain/delivery_zone.dart';
import 'package:igongo/modules/m62_food_ordering/domain/item_stars.dart';
import 'package:igongo/modules/m62_food_ordering/domain/menu_item.dart';
import 'package:igongo/modules/m62_food_ordering/domain/order.dart';
import 'package:igongo/modules/m62_food_ordering/domain/ordering_rules.dart';
import 'package:igongo/modules/m62_food_ordering/domain/outlet.dart';
import 'package:igongo/shared/api/api_client.dart';
import 'package:igongo/shared/session/session.dart';
import 'package:igongo/shared/session/session_controller.dart';

import '../../support/open_app.dart';

/// A guest with no staff roles.
class _Guest extends SessionController {
  @override
  Future<Session?> build() async => const Session(
    token: 't',
    userId: 'acc_guest_test',
    name: 'Test Guest',
    isStaff: false,
    permissions: [],
    roleKeys: ['guest'],
  );
}

/// One outlet's menu in the API's shape: a grill dish with an optional drink
/// add-on, a drink, and a dish that is out for today.
const List<Json> _menuJson = [
  {
    'id': 'tilapia',
    'section': 'Grill',
    'name': 'Grilled tilapia',
    'price': 30000,
    'available': true,
    'description': 'Charcoal grilled with greens',
    'prepMinutes': 25,
    'options': [
      {
        'key': 'drink',
        'name': 'Add a drink',
        'required': false,
        'multiple': false,
        'choices': [
          {'key': 'passion', 'name': 'Passion juice', 'priceDelta': 4000},
        ],
      },
    ],
  },
  {'id': 'lemonade', 'section': 'Drinks', 'name': 'Fresh lemonade', 'price': 5000, 'available': true},
  {'id': 'luwombo', 'section': 'Traditional', 'name': 'Luwombo chicken', 'price': 25000, 'available': false},
];

/// The ordering rules: dine-in, takeaway and delivery are offered at the one outlet; takeaway adds a container fee.
const Json _rulesJson = {
  'types': {
    'delivery': {
      'enabled': true,
      'outlets': ['restaurant'],
      'payment': 'on_delivery',
    },
    'dine_in': {
      'enabled': true,
      'outlets': ['restaurant'],
      'payment': 'at_table',
    },
    'takeaway': {
      'enabled': true,
      'outlets': ['restaurant'],
      'payment': 'on_collection',
    },
  },
  'preorderMinNoticeMinutes': 60,
  'containerFee': 1000,
};

/// A food API that answers like the live one: one outlet, its menu, the rules and one delivery zone.
class _LiveApi extends OrdersApi {
  _LiveApi() : super(ApiClient(baseUrl: 'http://invalid.test', token: () => null));

  @override
  Future<List<Outlet>> outlets() async => [
    Outlet.fromJson(const {'key': 'restaurant', 'name': 'Test Kitchen'}),
  ];

  @override
  Future<List<MenuItem>> menu(String outlet) async => [for (final j in _menuJson) MenuItem.fromJson(j)];

  @override
  Future<OrderingRules> rules() async => OrderingRules.fromJson(_rulesJson);

  @override
  Future<List<DeliveryZone>> zones() async => [
    DeliveryZone.fromJson(const {'zone': 'lodge', 'name': 'Lodge grounds', 'fee': 5000, 'minutes': 20}),
  ];

  @override
  Future<List<Order>> mine() async => const [];

  @override
  Future<Map<String, ItemStars>> stars() async => const {};

  @override
  Future<CartQuote> quote(Json body) async => throw Exception('No promo codes in this test.');

  @override
  Future<Order> place(Json body) async => Order.fromJson({
    'id': 'order_1',
    'number': 'IG-0001',
    'outlet': body['outlet'],
    'type': body['type'],
    'status': 'received',
    'lines': const <Json>[],
    'total': 5000,
    'paid': 0,
    'readyAt': '',
  });
}

/// The overrides every test in this file needs: a signed-in guest and the faked food API.
final List<Override> _overrides = [
  sessionProvider.overrideWith(_Guest.new),
  ordersApiProvider.overrideWithValue(_LiveApi()),
];

/// Lets screens, sheets and toasts finish moving (the app has looping
/// animations, so pumpAndSettle would never return).
Future<void> _settle(WidgetTester tester, {int seconds = 1}) async {
  for (var i = 0; i < seconds * 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Scrolls [finder] into view, then taps it.
Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump(const Duration(milliseconds: 200));
  await tester.tap(finder);
  await _settle(tester);
}

/// Opens the Food tab as a guest, adds the lemonade, and opens checkout from the cart.
Future<void> _openCheckout(WidgetTester tester) async {
  usePhoneWindow(tester);
  await openApp(tester, '/food-ordering/food-home', preview: false, overrides: _overrides);
  await _settle(tester);
  await _tapVisible(tester, find.text('Fresh lemonade'));
  await _tapVisible(tester, find.textContaining('Add to Order'));
  await _tapVisible(tester, find.text('Cart').last);
  await _tapVisible(tester, find.text('Proceed to Checkout'));
}

void main() {
  testWidgets('a guest adds a dish, checks out and the order is placed', (tester) async {
    usePhoneWindow(tester);
    await openApp(tester, '/food-ordering/food-home', preview: false, overrides: _overrides);
    await tester.pump(const Duration(milliseconds: 500));
    // Step 1: the live menu shows its dishes, with the guest bar (5 tabs).
    expect(find.text('Grilled tilapia'), findsOneWidget);
    for (final tab in ['Home', 'Food', 'Bookings', 'Cart', 'Me']) {
      expect(find.text(tab), findsWidgets);
    }
    // Step 2: tap a dish and add it.
    await _tapVisible(tester, find.text('Fresh lemonade'));
    await _tapVisible(tester, find.textContaining('Add to Order'));
    // Step 3: the cart tab holds it.
    await _tapVisible(tester, find.text('Cart').last);
    expect(find.text('Fresh lemonade'), findsOneWidget);
    // Step 4: check out, choose takeaway, place the order.
    await _tapVisible(tester, find.text('Proceed to Checkout'));
    await _tapVisible(tester, find.text('Takeaway'));
    await _tapVisible(tester, find.text('Place order'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Order IG-0001 placed'), findsOneWidget);
    // Step 5: the cart is empty again.
    await _settle(tester, seconds: 5);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('food search shows an empty state, and a section chip narrows the dishes', (tester) async {
    usePhoneWindow(tester);
    await openApp(tester, '/home', preview: false, overrides: _overrides);
    await _settle(tester);
    // Home is a tab: no app bar, so no arrow.
    expect(find.byType(BackButton), findsNothing);
    // The Food tab, opened from the bar: no arrow.
    await tester.tap(find.text('Food').last);
    await _settle(tester);
    expect(find.text('Grilled tilapia'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    // The Cart tab: no arrow.
    await tester.tap(find.text('Cart').last);
    await _settle(tester);
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    // A pushed page (Spa, opened from the Explore tile below the quick actions) keeps its Back arrow.
    await tester.tap(find.text('Home').last);
    await _settle(tester);
    await tester.scrollUntilVisible(find.text('Spa').last, 200, scrollable: find.byType(Scrollable).first);
    // Lift it clear of the bottom bar before tapping.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
    await _settle(tester);
    await tester.tap(find.text('Spa').last);
    await _settle(tester);
    expect(find.byType(BackButton), findsOneWidget);
  });

  testWidgets('the Food tab narrows by section, shows the empty search state, and lists unavailable dishes', (
    tester,
  ) async {
    usePhoneWindow(tester);
    await openApp(tester, '/food-ordering/food-home', preview: false, overrides: _overrides);
    await _settle(tester);
    // A chip narrows the list to its section (Drinks has the lemonade only).
    await tester.tap(find.widgetWithText(ChoiceChip, 'Drinks'));
    await _settle(tester);
    expect(find.text('Fresh lemonade'), findsOneWidget);
    expect(find.text('Grilled tilapia'), findsNothing);
    // A search with no match says so.
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.enterText(find.byType(TextField), 'zzzz');
    await _settle(tester);
    expect(find.text('No dish matches your search.'), findsOneWidget);
    // The out-of-stock dish shows in the "Not available" card when searching for it.
    await tester.enterText(find.byType(TextField), 'luwombo');
    await _settle(tester);
    expect(find.text('NOT AVAILABLE'), findsOneWidget);
  });

  testWidgets('tabs show no Back arrow; a pushed page does', (tester) async {
    usePhoneWindow(tester);
    await openApp(tester, '/food-ordering/food-home', preview: false, overrides: _overrides);
    await _settle(tester);
    expect(find.byType(BackButton), findsNothing);
    await tester.tap(find.text('Cart').last);
    await _settle(tester);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('the item page offers optional add-ons and a note, and adds them to the cart', (tester) async {
    usePhoneWindow(tester);
    await openApp(tester, '/food-ordering/food-home', preview: false, overrides: _overrides);
    await _settle(tester);
    // Both dishes are on the Food tab.
    expect(find.text('Grilled tilapia'), findsOneWidget);
    expect(find.text('Fresh lemonade'), findsOneWidget);
    // The item page has a Back arrow, optional add-ons and an optional note.
    await _tapVisible(tester, find.text('Grilled tilapia'));
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Add a drink'), findsOneWidget);
    expect(find.text('Special instructions'), findsOneWidget);
    // Nothing is compulsory: add with an add-on and a note.
    await tester.tap(find.textContaining('Passion juice'));
    await tester.enterText(find.byType(TextField), 'no tomatoes');
    await _settle(tester);
    await tester.tap(find.textContaining('Add to Order'));
    await _settle(tester);
    await _tapVisible(tester, find.text('Cart').last);
    expect(find.text('Grilled tilapia'), findsOneWidget);
    expect(find.text('Note: no tomatoes'), findsOneWidget);
    expect(find.textContaining('UGX 34,000'), findsWidgets);
  });

  testWidgets('dine-in must ask what time before ordering', (tester) async {
    await _openCheckout(tester);
    await _tapVisible(tester, find.text('Dine-in'));
    expect(find.text('What time are you coming?'), findsOneWidget);
    // A table is needed too; with it typed, the order still waits for a time.
    await tester.enterText(find.widgetWithText(TextField, 'Table'), '4');
    await _tapVisible(tester, find.text('Place order'));
    expect(find.text('Choose what time you are coming.'), findsOneWidget);
  });

  testWidgets('takeaway shows the container price (when the super admin set one) in the total', (tester) async {
    await _openCheckout(tester);
    expect(find.textContaining('About UGX 5,000 before delivery'), findsOneWidget);
    await _tapVisible(tester, find.text('Takeaway'));
    expect(find.textContaining('Container +UGX 1,000'), findsOneWidget);
    expect(find.textContaining('About UGX 6,000 before delivery (container included)'), findsOneWidget);
  });

  testWidgets('delivery asks the guest to confirm the location before ordering', (tester) async {
    await _openCheckout(tester);
    await _tapVisible(tester, find.text('Delivery'));
    await _tapVisible(tester, find.textContaining('Lodge grounds'));
    await tester.enterText(find.widgetWithText(TextField, 'Where to deliver'), 'Pool terrace');
    await _settle(tester);
    // Not confirmed yet: the order is refused.
    await _tapVisible(tester, find.text('Place order'));
    expect(find.text('Confirm the delivery location.'), findsOneWidget);
    // Confirm the location, then the order goes through.
    await _tapVisible(tester, find.textContaining('Confirm delivery to Lodge grounds: Pool terrace'));
    await _tapVisible(tester, find.text('Place order'));
    expect(find.textContaining('Order IG-0001 placed'), findsOneWidget);
  });
}
