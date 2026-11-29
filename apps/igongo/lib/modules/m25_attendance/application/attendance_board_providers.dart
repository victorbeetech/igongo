// The attendance board's live data for the app's screens (Riverpod).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/session/session_controller.dart';
import '../data/attendance_board_api.dart';
import '../domain/board_row.dart';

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
