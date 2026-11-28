// Tests the venue status line the Food tab shows: open, closed with a note, closed without one.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/domain/outlet.dart';

void main() {
  // An open venue says it takes app orders.
  test('an open venue says so', () {
    expect(const Outlet(key: 'r', name: 'Restaurant').statusLine, 'Open for app orders');
  });

  // A closed venue with a note shows the note.
  test('a closed venue shows its note', () {
    const o = Outlet(key: 'r', name: 'Restaurant', open: false, closedNote: 'Refit until Monday');
    expect(o.statusLine, 'Closed: Refit until Monday');
  });

  // A closed venue with no note still says it is closed.
  test('a closed venue without a note says it is closed', () {
    expect(const Outlet(key: 'r', name: 'Restaurant', open: false).statusLine, 'Closed right now');
  });

  // The API's JSON: a missing open flag counts as open.
  test('fromJson reads open and the note, and defaults to open', () {
    expect(Outlet.fromJson({'key': 'r', 'name': 'R'}).open, isTrue);
    final closed = Outlet.fromJson({'key': 'r', 'name': 'R', 'open': false, 'closedNote': 'Closed today'});
    expect(closed.open, isFalse);
    expect(closed.closedNote, 'Closed today');
  });
}
