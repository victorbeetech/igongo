// One person on the attendance board for a day: present (with their day) or absent.

import '../../../shared/api/api_client.dart';
import 'day_summary.dart';

/// A staff member on today's board.
class BoardRow {
  /// Creates a board row.
  const BoardRow({required this.name, required this.staffNumber, required this.department, required this.day});

  /// Reads one row from the API's JSON. `state` says whether the person clocked in; absent rows have no day.
  factory BoardRow.fromJson(Json json) {
    // The person's record: name, card number and department.
    final staff = json['staff'] as Json;
    final present = json['state'] == 'present';
    return BoardRow(
      name: '${staff['name']}',
      staffNumber: '${staff['staffNumber']}',
      department: staff['department'] as String?,
      // Present rows carry the day's times; absent rows have none, so the day is null.
      day: present ? DaySummary.fromJson(json) : null,
    );
  }

  /// The person's name for people.
  final String name;

  /// The number printed on the card, such as `IGG-0042`.
  final String staffNumber;

  /// The department key, or null when the person has none.
  final String? department;

  /// The day's times and late mark; null when the person has not clocked in yet.
  final DaySummary? day;

  /// The person has clocked in at least once today.
  bool get present => day != null;

  /// The person is on site right now (their last clock was an "in").
  bool get onSite => day?.onSite ?? false;
}
