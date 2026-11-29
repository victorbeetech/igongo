// Shared fakes for the checkout tests: a signed-in guest, a cart with one dish,
// and a fake food, payment and delivery API (a mock HTTP client that returns the
// same JSON shapes the real APIs send). Nothing reaches the network or the server.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:igongo/modules/m62_food_ordering/application/cart_controller.dart';
import 'package:igongo/modules/m62_food_ordering/domain/cart_line.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/checkout_location_screen.dart';
import 'package:igongo/shared/api/api_client.dart';
import 'package:igongo/shared/session/session.dart';
import 'package:igongo/shared/session/session_controller.dart';
import 'package:igongo/shared/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A guest with no staff roles, signed in.
class CheckoutGuest extends SessionController {
  @override
  Future<Session?> build() async => const Session(
    token: 't',
    userId: 'acc_guest_test',
    name: 'Guest',
    isStaff: false,
    permissions: [],
    roleKeys: ['guest'],
  );
}

/// A cart that already holds one dish at outlet `restaurant`.
class CheckoutSeededCart extends CartController {
  @override
  Cart build() => (
    outlet: 'restaurant',
    lines: const [CartLine(itemId: 'i1', name: 'Rolex', quantity: 1, unitPrice: 5000, options: [])],
  );
}

/// The rules for one outlet: every type on, and `payment` for each type given by [payment].
Json checkoutRules(String payment) => {
  'types': {
    for (final t in ['delivery', 'room_service', 'dine_in', 'takeaway', 'pre_order'])
      t: {'enabled': true, 'outlets': <String>[], 'payment': payment},
  },
  'preorderMinNoticeMinutes': 60,
  'containerFee': 0,
};

/// The fake food, payment and delivery API. [placed] collects the order bodies the app sends.
class CheckoutFakeApi {
  CheckoutFakeApi({required this.payment, required this.placed, required this.paid, Json? seeded}) : _order = seeded;

  /// `later` (pay at the desk) or `before` (pay now).
  final String payment;

  /// Order bodies the app placed, for the tests to read.
  final List<Json> placed;

  /// Payment requests the app sent, for the tests to read.
  final List<Json> paid;

  /// The order listed in "my orders": the one placed last, or a seeded one.
  Json? _order;

  /// The fake client the app's API calls go to.
  ApiClient get client => ApiClient(
    baseUrl: 'https://api.test',
    token: () => 'test-token',
    client: MockClient((request) async {
      final path = request.url.path;
      Object? body;
      switch (request.method) {
        case 'GET':
          body = switch (path) {
            '/api/menu/outlets' => {'items': [{'key': 'restaurant', 'name': 'Restaurant'}]},
            '/api/orders/rules' => checkoutRules(payment),
            '/api/delivery/zones' => {
              'items': [
                {'zone': 'z1', 'name': 'Mugore', 'fee': 3000, 'minutes': 20},
              ],
            },
            '/api/orders/stars' || '/api/orders/cart' || '/api/orders/location' => {'items': <Json>[]},
            '/api/orders/mine' => {'items': [?_order]},
            '/api/payments/methods' => {
              'items': [
                {'method': 'mtn_momo', 'name': 'MTN Mobile Money', 'kind': 'prompt'},
                {'method': 'cash', 'name': 'Cash', 'kind': 'staff'},
              ],
              'preview': <Json>[],
            },
            '/api/delivery/track/ord_1' => {'status': 'on_the_way', 'code': '4821', 'minutes': 20, 'riderName': 'Asiimwe'},
            _ => null,
          };
        case 'POST':
          final json = request.body.isEmpty ? <String, dynamic>{} : jsonDecode(request.body) as Json;
          switch (path) {
            case '/api/orders/quote':
              body = {'subtotal': 5000, 'discount': 0, 'deliveryFee': 0, 'containerFee': 0, 'total': 5000, 'readyAt': '2026-11-29T12:00:00.000Z'};
            case '/api/orders':
              placed.add(json);
              _order = {
                'id': 'ord_1',
                'number': 'F-0001',
                'outlet': 'restaurant',
                'type': json['type'],
                'status': payment == 'before' ? 'awaiting_payment' : 'received',
                'lines': [
                  {'name': 'Rolex', 'quantity': 1, 'lineTotal': 5000},
                ],
                'total': 5000,
                'paid': 0,
                'readyAt': '2026-11-29T12:00:00.000Z',
              };
              body = _order;
            case '/api/payments/pay':
              paid.add(json);
              body = {'id': 'pay_1', 'label': 'Order F-0001', 'method': json['method'], 'amount': 5000, 'status': 'succeeded'};
          }
      }
      if (body == null) return http.Response('not found', 404);
      return http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});
    }),
  );
}

/// Pumps [home] signed in with the seeded cart and the fake [api].
Future<void> pumpCheckout(
  WidgetTester tester,
  ApiClient api, {
  Widget home = const CheckoutLocationScreen(),
  bool dark = false,
}) async {
  tester.view.physicalSize = const Size(390, 844) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(api),
        sessionProvider.overrideWith(CheckoutGuest.new),
        cartProvider.overrideWith(CheckoutSeededCart.new),
      ],
      child: MaterialApp(
        theme: IgongoTheme.light,
        darkTheme: IgongoTheme.dark,
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        home: home,
      ),
    ),
  );
  await settleCheckout(tester);
}


/// Lets the screens load and animations move (the app has looping animations, so pumpAndSettle would never return).
Future<void> settleCheckout(WidgetTester tester, {int ms = 1000}) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
