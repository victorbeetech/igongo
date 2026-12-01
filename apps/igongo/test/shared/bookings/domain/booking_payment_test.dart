// The payment state of a booking: pay on arrival, paid in full, and the
// receipt copy made straight after a payment.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/bookings/domain/booking.dart';

/// A booking with a [total], an amount [paid] and a [status] (the rest is filler).
Booking _b({required int total, required int paid, required String status}) => Booking(
  id: '9',
  code: 'RB-9',
  qr: 'IGG:RB-9',
  offeringName: 'Spa treatment',
  units: 1,
  total: total,
  paid: paid,
  status: status,
);

void main() {
  test('a confirmed booking with nothing paid is paid on arrival', () {
    final b = _b(total: 150000, paid: 0, status: 'confirmed');
    expect(b.payOnArrival, isTrue);
    expect(b.paidInFull, isFalse);
    expect(b.owed, 150000);
  });

  test('a paid booking is paid in full, not on arrival', () {
    final b = _b(total: 150000, paid: 150000, status: 'confirmed');
    expect(b.payOnArrival, isFalse);
    expect(b.paidInFull, isTrue);
    expect(b.owed, 0);
  });

  test('a deposit still due is not pay on arrival', () {
    expect(_b(total: 150000, paid: 0, status: 'awaiting_payment').payOnArrival, isFalse);
  });

  test('a free booking and a request are never pay on arrival', () {
    expect(_b(total: 0, paid: 0, status: 'confirmed').payOnArrival, isFalse);
    expect(_b(total: 150000, paid: 0, status: 'requested').payOnArrival, isFalse);
  });

  test('withPaid records the amount and keeps everything else', () {
    final b = _b(total: 150000, paid: 0, status: 'confirmed').withPaid(150000);
    expect(b.paid, 150000);
    expect(b.paidInFull, isTrue);
    expect(b.code, 'RB-9');
    expect(b.offeringName, 'Spa treatment');
  });
}
