// The banner list edits: add, replace, delete, move. Sort orders stay 0, 1, 2.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/content/domain/banner_list.dart';

void main() {
  // Three banners in order: a, b, c.
  final list = [
    {'id': 'a', 'active': true, 'sortOrder': 0, 'title': 'A'},
    {'id': 'b', 'active': true, 'sortOrder': 1, 'title': 'B'},
    {'id': 'c', 'active': false, 'sortOrder': 2, 'title': 'C'},
  ];

  test('moving a banner renumbers the list', () {
    final moved = movedBanner(list, 2, 0);
    expect([for (final b in moved) b['id']], ['c', 'a', 'b']);
    expect([for (final b in moved) b['sortOrder']], [0, 1, 2]);
  });

  test('a move out of range or to the same place changes nothing', () {
    expect(identical(movedBanner(list, 0, 0), list), isTrue);
    expect(identical(movedBanner(list, 0, 5), list), isTrue);
  });

  test('saving a banner with a known id replaces it in place', () {
    final out = savedBanner(list, {'id': 'b', 'active': true, 'sortOrder': 9, 'title': 'B2'});
    expect([for (final b in out) b['title']], ['A', 'B2', 'C']);
  });

  test('saving a new banner appends it at the end', () {
    final out = savedBanner(list, {'id': 'd', 'active': true, 'sortOrder': 0, 'title': 'D'});
    expect([for (final b in out) b['id']], ['a', 'b', 'c', 'd']);
    expect(out.last['sortOrder'], 3);
  });

  test('deleting a banner removes it and renumbers the rest', () {
    final out = withoutBanner(list, 'a');
    expect([for (final b in out) b['id']], ['b', 'c']);
    expect([for (final b in out) b['sortOrder']], [0, 1]);
  });

  test('a new banner is switched on and gets an id', () {
    final b = newBanner(DateTime.utc(2026, 11, 28), sortOrder: 4);
    expect(b['active'], isTrue);
    expect(b['sortOrder'], 4);
    expect('${b['id']}', startsWith('banner-'));
  });
}
