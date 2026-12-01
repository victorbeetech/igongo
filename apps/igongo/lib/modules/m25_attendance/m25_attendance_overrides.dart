// The hand-made screens of module 25 (Attendance), by screen number, live
// from the API. Every other screen of the module uses a shared layout.

import '../../shared/catalog/catalog.dart';
import 'presentation/attendance_detail/attendance_detail_screen.dart';
import 'presentation/attendance_today/attendance_today_screen.dart';
import 'presentation/clock_in/clock_in_screen.dart';
import 'presentation/my_attendance/my_attendance_screen.dart';
import 'presentation/on_site/on_site_screen.dart';

/// Module 25's hand-made screens.
final m25Overrides = <String, ScreenOverride>{
  'S25-01': (_, s) => ClockInScreen(s),
  'S25-03': (_, s) => MyAttendanceScreen(s),
  'S25-04': (_, s) => AttendanceTodayScreen(s),
  'S25-06': (_, s) => OnSiteScreen(s),
  'S25-07': (_, s) => AttendanceDetailScreen(s),
};
