// Checks the venue hours label: today's hours in short words, a closed day,
// and no label for a venue with no hours (always open).

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/domain/day_hours.dart';
import 'package:igongo/modules/m62_food_ordering/domain/venue_hours.dart';

void main() {
  // A week with the same 07:00 to 23:00 every day, except Monday (index 1) closed.
  final week = [
    for (var d = 0; d < 7; d++) d == 1 ? null : const DayHours(open: '07:00', close: '23:00'),
  ];

  // 2026-11-29 is a Sunday. 12:00 UTC is 15:00 in hotel time (UTC+3), still Sunday.
  final sunday = DateTime.utc(2026, 11, 29, 12);
  // 2026-11-30 is a Monday, the closed day.
  final monday = DateTime.utc(2026, 11, 30, 12);

  test('shows today\'s hours in short words', () {
    expect(todaysHoursLabel(week, sunday), '7am - 11pm');
  });

  test('a closed day says so', () {
    expect(todaysHoursLabel(week, monday), 'Closed today');
  });

  test('minutes show only when they are not on the hour', () {
    final half = [for (var d = 0; d < 7; d++) const DayHours(open: '07:30', close: '00:00')];
    expect(todaysHoursLabel(half, sunday), '7:30am - 12am');
  });

  test('no hours means always open, so no label', () {
    expect(todaysHoursLabel(null, sunday), isNull);
  });

  test('the day changes at midnight in hotel time, not UTC', () {
    // 2026-11-28 22:30 UTC is 2026-11-29 01:30 in hotel time: still Sunday there.
    expect(todaysHoursLabel(week, DateTime.utc(2026, 11, 28, 22, 30)), '7am - 11pm');
  });
}
