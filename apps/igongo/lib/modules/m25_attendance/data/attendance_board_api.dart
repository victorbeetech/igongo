// The attendance board endpoints (`/api/attendance/board` and `/on-site`), as typed calls.
// A separate file so the board's calls stay apart from the person's own clock calls.

import '../../../shared/api/api_client.dart';
import '../domain/board_row.dart';
import '../domain/clock_event.dart';

/// Calls the board part of the Attendance API.
class AttendanceBoardApi {
  /// Creates the calls on [_api].
  const AttendanceBoardApi(this._api);

  /// The app's HTTP client.
  final ApiClient _api;

  /// Everyone in my scope for [date] (`YYYY-MM-DD`), or today when null (S25-04).
  Future<List<BoardRow>> board({String? date}) async {
    final json = await _api.get(date == null ? '/api/attendance/board' : '/api/attendance/board?date=$date');
    return [for (final r in json['rows'] as List<dynamic>) BoardRow.fromJson(r as Json)];
  }

  /// Everyone in my scope who is on site right now (S25-06).
  Future<List<BoardRow>> onSite() async {
    final json = await _api.get('/api/attendance/on-site');
    return [for (final r in json['rows'] as List<dynamic>) BoardRow.fromJson(r as Json)];
  }

  /// One person's clock events on [date] (`YYYY-MM-DD`), for the attendance detail (S25-07).
  Future<List<ClockEvent>> eventsOn({required String staffId, required String date}) async {
    final json = await _api.get('/api/attendance/events?from=$date&to=$date&staffId=$staffId');
    return [for (final e in json['events'] as List<dynamic>) ClockEvent.fromJson(e as Json)];
  }
}
