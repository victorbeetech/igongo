// Reading a restaurant from the API: its hours, its gallery and whether it is open now.
// The JSON is the same shape the API sends (see modules/menu-catalogue outlet-view).

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/domain/outlet.dart';

void main() {
  test('reads hours, the gallery and the open flag', () {
    final o = Outlet.fromJson({
      'key': 'restaurant',
      'name': 'Main restaurant',
      'photoUrl': null,
      'photos': [
        {'id': 'p1', 'url': 'https://api.example/photos/p1', 'sortOrder': 0, 'thumbnail': true},
        {'id': 'p2', 'url': 'https://api.example/photos/p2', 'sortOrder': 1, 'thumbnail': false},
      ],
      'hours': [
        null,
        {'open': '07:00', 'close': '22:00'},
        {'open': '07:00', 'close': '22:00'},
        {'open': '07:00', 'close': '22:00'},
        {'open': '07:00', 'close': '22:00'},
        {'open': '07:00', 'close': '22:00'},
        {'open': '07:00', 'close': '23:00'},
      ],
      'temporarilyClosed': false,
      'closedNote': null,
      'open': false,
    });
    expect(o.photos, ['https://api.example/photos/p1', 'https://api.example/photos/p2']);
    expect(o.hours, hasLength(7));
    expect(o.hours!.first, isNull); // Sunday is closed
    expect(o.hours![1]!.open, '07:00');
    expect(o.hours![6]!.close, '23:00');
    expect(o.open, isFalse);
  });

  test('no hours and no gallery reads as always open with nothing to show', () {
    final o = Outlet.fromJson({'key': 'pool', 'name': 'Pool bar', 'photoUrl': null});
    expect(o.hours, isNull);
    expect(o.photos, isEmpty);
    expect(o.temporarilyClosed, isFalse);
    expect(o.open, isTrue);
  });
}
