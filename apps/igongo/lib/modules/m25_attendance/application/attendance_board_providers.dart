// The attendance board's live data for the app's screens (Riverpod).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/session/session_controller.dart';
import '../data/attendance_board_api.dart';
import '../domain/board_row.dart';
import '../domain/clock_event.dart';

/// The board part of the Attendance API on the app's client.
final attendanceBoardApiProvider = Provider((ref) => AttendanceBoardApi(ref.watch(apiClientProvider)));

/// Today's board for my scope; reloads when the session changes.
final attendanceBoardProvider = FutureProvider.autoDispose<List<BoardRow>>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(attendanceBoardApiProvider).board();
});

/// Who is on site right now in my scope; reloads when the session changes.
final onSiteProvider = FutureProvider.autoDispose<List<BoardRow>>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(attendanceBoardApiProvider).onSite();
});

/// One person's clock events today, by staff ID (S25-07); reloads when the session changes.
final personEventsProvider = FutureProvider.autoDispose.family<List<ClockEvent>, String>((ref, staffId) {
  ref.watch(sessionProvider);
  // Today's hotel day, as the API's date (the phone's date is the same day as the hotel's, Kampala time is UTC+3).
  final now = DateTime.now().toUtc().add(const Duration(hours: 3));
  final today = now.toIso8601String().substring(0, 10);
  return ref.watch(attendanceBoardApiProvider).eventsOn(staffId: staffId, date: today);
});
