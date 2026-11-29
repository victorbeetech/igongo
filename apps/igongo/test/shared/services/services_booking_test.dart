// Tests for booking each kind of service (slot, nights, stock, enquiry) through
// the shared flow, with a fake API that records what is sent. Covers the card
// mapping for Home and Bookings, the booking call for each kind, and the step
// after booking (a request, a free booking, or a booking that owes money).
// No network: the bookings API is replaced by a fake.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/bookings/application/bookings_providers.dart';
import 'package:igongo/shared/bookings/data/bookings_api.dart';
import 'package:igongo/shared/bookings/domain/booking.dart';
import 'package:igongo/shared/bookings/domain/offering.dart';
import 'package:igongo/shared/bookings/presentation/booking_confirmed_screen.dart';
import 'package:igongo/shared/bookings/presentation/booking_next.dart';
import 'package:igongo/shared/bookings/presentation/booking_payment_screen.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_submit.dart';
import 'package:igongo/shared/services/services_experiences.dart';
import 'package:igongo/shared/services/services_place.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';
import 'package:material_ui/material_ui.dart';

/// One call the fake received: what was booked and with which details.
typedef _Sent = ({String offeringId, int units, String? date, String? endDate, String? slot});

/// A bookings API that records each booking instead of sending it.
class _FakeBookingsApi extends Fake implements BookingsApi {
  _FakeBookingsApi(this.reply);

  /// The booking the fake answers with (its status and balance decide the next step).
  final Booking reply;

  /// Every booking request, in order.
  final List<_Sent> sent = [];

  @override
  Future<Booking> book({
    required String offeringId,
    required int units,
    String? date,
    String? endDate,
    String? slot,
    String? notes,
  }) async {
    // Step 1: record the call exactly as the app made it.
    sent.add((offeringId: offeringId, units: units, date: date, endDate: endDate, slot: slot));
    return reply;
  }
}

/// Builds one service from the API's JSON shape. Prices are 0 (not set by the admin yet).
Offering _service(String id, String kind, String name, {String? description, Map<String, String> details = const {}}) =>
    Offering.fromJson({
      'id': id,
      'kind': kind,
      'name': name,
      'price': 0,
      'capacity': 0,
      'slots': const <String>[],
      'description': description,
      'onDate': null,
      'details': details,
    });

/// A booking as the API answers it, with the given status and money.
Booking _booking({String status = 'confirmed', int total = 0, int paid = 0}) => Booking.fromJson({
  'id': 'b1',
  'code': 'IGG-1',
  'qr': 'qr',
  'offeringName': 'Test service',
  'units': 1,
  'total': total,
  'paid': paid,
  'status': status,
});

/// Pumps a button that runs [onTap] with the app's ref and context, inside a fake API.
Future<void> _pumpBookingButton(
  WidgetTester tester,
  _FakeBookingsApi api,
  Future<void> Function(BuildContext context, WidgetRef ref) onTap,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [bookingsApiProvider(servicesPlace).overrideWith((ref) => api)],
      child: MaterialApp(
        theme: IgongoTheme.light,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => GestureDetector(
              key: const Key('book'),
              onTap: () => onTap(context, ref),
              child: const SizedBox(width: 200, height: 80, child: Text('Book')),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Pumps a plain app page and hands its context to [onReady] (for opening screens from it).
Future<void> _pumpHost(WidgetTester tester, void Function(BuildContext context) onReady) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        theme: IgongoTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              onReady(context);
              return const Text('list');
            },
          ),
        ),
      ),
    ),
  );
}

void main() {
  // Step 1: the card mapping that Home and Bookings show.
  group('service cards', () {
    test('one card per service, titled with its name, and no price while the admin has not set one', () {
      final cards = experiencesOf([
        _service('s1', 'nights', 'Executive Room'),
        _service('s2', 'enquiry', 'Conferences', description: 'Meeting rooms'),
      ]);
      expect(cards.map((c) => c.title), ['Executive Room', 'Conferences']);
      expect(cards.first.badge, 'Stay');
      expect(cards.first.priceText, '');
      expect(cards.last.subtitle, 'Meeting rooms');
    });

    test('each kind gets its own badge and icon', () {
      final kinds = {
        'nights': ('Stay', 'stay'),
        'slot': ('Book a time', 'spa'),
        'stock': ('Shop', 'shop'),
        'enquiry': ('Request', 'events'),
      };
      for (final entry in kinds.entries) {
        final card = experiencesOf([_service('x', entry.key, 'Name')]).single;
        expect(card.badge, entry.value.$1, reason: entry.key);
        expect(card.icon, entry.value.$2, reason: entry.key);
      }
    });
  });

  // Step 2: each kind is booked with the details it needs.
  group('booking each kind through the shared flow', () {
    final reply = _booking();

    testWidgets('a time slot is booked with its date and slot', (tester) async {
      final api = _FakeBookingsApi(reply);
      final spa = _service('spa-1', 'slot', 'Spa and Sauna');
      await _pumpBookingButton(
        tester,
        api,
        (context, ref) => submitFlowBooking(
          context,
          ref,
          servicesPlace,
          lines: [(offering: spa, units: 2)],
          date: '2026-12-01',
          slot: '10:00',
        ),
      );
      await tester.tap(find.byKey(const Key('book')));
      await tester.pumpAndSettle();
      expect(api.sent.single, (offeringId: 'spa-1', units: 2, date: '2026-12-01', endDate: null, slot: '10:00'));
    });

    testWidgets('a stay is booked with its check-in and check-out', (tester) async {
      final api = _FakeBookingsApi(reply);
      final room = _service('room-1', 'nights', 'Executive Room');
      await _pumpBookingButton(
        tester,
        api,
        (context, ref) => submitFlowBooking(
          context,
          ref,
          servicesPlace,
          lines: [(offering: room, units: 1)],
          date: '2026-12-01',
          endDate: '2026-12-03',
        ),
      );
      await tester.tap(find.byKey(const Key('book')));
      await tester.pumpAndSettle();
      expect(api.sent.single, (offeringId: 'room-1', units: 1, date: '2026-12-01', endDate: '2026-12-03', slot: null));
    });

    testWidgets('a shop item is booked by the number of units, with no date', (tester) async {
      final api = _FakeBookingsApi(reply);
      final craft = _service('craft-1', 'stock', 'Craft Village');
      await _pumpBookingButton(
        tester,
        api,
        (context, ref) => submitFlowBooking(context, ref, servicesPlace, lines: [(offering: craft, units: 3)]),
      );
      await tester.tap(find.byKey(const Key('book')));
      await tester.pumpAndSettle();
      expect(api.sent.single, (offeringId: 'craft-1', units: 3, date: null, endDate: null, slot: null));
    });

    testWidgets('an enquiry is sent as a request for the day picked', (tester) async {
      final api = _FakeBookingsApi(_booking(status: 'requested'));
      final safari = _service('safari-1', 'enquiry', 'Safari');
      await _pumpBookingButton(
        tester,
        api,
        (context, ref) => submitFlowBooking(
          context,
          ref,
          servicesPlace,
          lines: [(offering: safari, units: 1)],
          date: '2026-12-05',
          notes: 'Two guests',
        ),
      );
      await tester.tap(find.byKey(const Key('book')));
      await tester.pumpAndSettle();
      expect(api.sent.single.offeringId, 'safari-1');
      expect(api.sent.single.date, '2026-12-05');
    });

    testWidgets('several lines book each on its own, and only the lines with units', (tester) async {
      final api = _FakeBookingsApi(reply);
      final pool = _service('pool-1', 'slot', 'Heated Pool');
      final spa = _service('spa-1', 'slot', 'Spa and Sauna');
      final museum = _service('museum-1', 'slot', 'Erijukiro Museum');
      await _pumpBookingButton(
        tester,
        api,
        (context, ref) => submitFlowBooking(
          context,
          ref,
          servicesPlace,
          lines: [(offering: pool, units: 1), (offering: spa, units: 0), (offering: museum, units: 2)],
          date: '2026-12-01',
          slot: '09:00',
        ),
      );
      await tester.tap(find.byKey(const Key('book')));
      await tester.pumpAndSettle();
      expect(api.sent.map((s) => s.offeringId), ['pool-1', 'museum-1']);
      expect(api.sent.last.units, 2);
    });
  });

  // Step 3: what happens after the booking is received.
  group('the step after booking', () {
    testWidgets('a request says so and goes back', (tester) async {
      late BuildContext listCtx;
      await _pumpHost(tester, (context) => listCtx = context);
      // Step 1: the form is a pushed page, so going back has a page to leave.
      late BuildContext formCtx;
      Navigator.of(listCtx).push(
        MaterialPageRoute<void>(
          builder: (context) {
            formCtx = context;
            return const Scaffold(body: Text('form'));
          },
        ),
      );
      await tester.pumpAndSettle();
      // Step 2: the request is sent; the toast shows at once, then the form closes.
      unawaited(openAfterBooking(formCtx, _booking(status: 'requested'), servicesPlace));
      await tester.pump();
      expect(find.text('Request sent'), findsWidgets);
      await tester.pumpAndSettle();
      expect(find.text('form'), findsNothing);
    });

    testWidgets('a booking with nothing owed opens the receipt', (tester) async {
      late BuildContext ctx;
      await _pumpHost(tester, (context) => ctx = context);
      unawaited(openAfterBooking(ctx, _booking(total: 0, paid: 0), servicesPlace));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(BookingConfirmedScreen), findsOneWidget);
    });

    testWidgets('a booking that owes money opens the payment step', (tester) async {
      late BuildContext ctx;
      await _pumpHost(tester, (context) => ctx = context);
      unawaited(openAfterBooking(ctx, _booking(total: 1, paid: 0), servicesPlace));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(BookingPaymentScreen), findsOneWidget);
    });
  });
}
