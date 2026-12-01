// Turns a venue's opening hours into the short words the venue card shows, such
// as "7am - 11pm" for today. Hours come from the API in hotel time (UTC+3),
// Sunday first. A venue with no hours is always open, so it has no label.

import 'day_hours.dart';

/// The hotel's time offset from UTC, in hours (Uganda is UTC+3).
const int kHotelUtcOffsetHours = 3;

/// Today's hours label for a venue, or null when it has no hours (always open).
/// A day with no hours reads "Closed today".
String? todaysHoursLabel(List<DayHours?>? hours, DateTime nowUtc) {
  // Step 1: no hours at all means the venue is always open, so there is nothing to show.
  if (hours == null || hours.length != 7) return null;
  // Step 2: the day index in hotel time, Sunday first (DateTime.sunday is 7, so 7 % 7 = 0).
  final hotelNow = nowUtc.add(const Duration(hours: kHotelUtcOffsetHours));
  final day = hours[hotelNow.weekday % 7];
  // Step 3: a closed day says so; an open day reads "open - close" in short words.
  if (day == null) return 'Closed today';
  return '${_clockWords(day.open)} - ${_clockWords(day.close)}';
}

/// Short words for an `HH:MM` time: "7am", "11pm", or "7:30am" when there are minutes.
String _clockWords(String hhmm) {
  // Step 1: split the hour and the minutes.
  final parts = hhmm.split(':');
  final hour24 = int.tryParse(parts.first) ?? 0;
  final minutes = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
  // Step 2: twelve-hour clock with am or pm; midnight and noon read as 12.
  final suffix = hour24 < 12 ? 'am' : 'pm';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  // Step 3: add the minutes only when they are not on the hour.
  final mins = minutes == 0 ? '' : ':${minutes.toString().padLeft(2, '0')}';
  return '$hour12$mins$suffix';
}
