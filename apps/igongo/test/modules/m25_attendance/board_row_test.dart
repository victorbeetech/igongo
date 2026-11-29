// Reads the attendance board from the API: a present person has a day with
// times and a late mark; an absent person has no day and is not on site.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m25_attendance/domain/board_row.dart';

void main() {
  test('a present person has their day and is on site when the last clock was in', () {
    final row = BoardRow.fromJson({
      'state': 'present',
      'staff': {'name': 'Grace', 'staffNumber': 'IGG-0042', 'department': 'kitchen'},
      'workDate': '2026-11-29',
      'firstIn': '2026-11-29T05:10:00Z',
      'lastOut': null,
      'minutesOnSite': 120,
      'late': true,
      'onSite': true,
    });
    expect(row.name, 'Grace');
    expect(row.present, isTrue);
    expect(row.onSite, isTrue);
    expect(row.day!.late, isTrue);
    expect(row.day!.minutesOnSite, 120);
  });

  test('an absent person has no day, is not present and not on site', () {
    final row = BoardRow.fromJson({
      'state': 'absent',
      'staff': {'name': 'Peter', 'staffNumber': 'IGG-0007', 'department': null},
    });
    expect(row.present, isFalse);
    expect(row.onSite, isFalse);
    expect(row.day, isNull);
    expect(row.department, isNull);
  });
}
