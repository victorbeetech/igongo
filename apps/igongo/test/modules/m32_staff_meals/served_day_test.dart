// Reads the canteen's served list from the API: counts per meal, and each
// served row with its person, time and card method. A row whose staff record
// is gone still reads, with a plain label.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m32_staff_meals/domain/served_day.dart';

void main() {
  test('reads counts and served rows', () {
    final day = ServedDay.fromJson({
      'date': '2026-11-29',
      'counts': {'lunch': 2, 'dinner': 0},
      'items': [
        {
          'mealKey': 'lunch',
          'method': 'nfc',
          'at': '2026-11-29T10:30:00Z',
          'staff': {'name': 'Grace', 'staffNumber': 'IGG-0042', 'department': 'kitchen'},
        },
      ],
    });
    expect(day.date, '2026-11-29');
    expect(day.counts, {'lunch': 2, 'dinner': 0});
    expect(day.items.single.staffName, 'Grace');
    expect(day.items.single.staffNumber, 'IGG-0042');
    expect(day.items.single.department, 'kitchen');
    expect(day.items.single.method, 'nfc');
  });

  test('a served row whose staff record is gone still reads', () {
    final day = ServedDay.fromJson({
      'date': '2026-11-29',
      'counts': {'lunch': 1},
      'items': [
        {'mealKey': 'lunch', 'method': 'manual', 'at': '2026-11-29T10:30:00Z', 'staff': null},
      ],
    });
    expect(day.items.single.staffName, 'Unknown person');
    expect(day.items.single.staffNumber, '');
    expect(day.items.single.department, isNull);
  });
}
