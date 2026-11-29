// S25-04 Attendance today, live: everyone in my scope, with their in time,
// late mark and whether they are on site. People who have not clocked in show as absent.
// Signed out, the prototype design shows.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/live/live_view.dart';
import '../../../../shared/screens/parts/purpose_text.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/screens/screen_layout.dart';
import '../../../../shared/ui/list_row/igongo_list_row.dart';
import '../../application/attendance_board_providers.dart';
import '../../domain/board_row.dart';
import '../clock_in/time_text.dart';

/// Attendance today.
class AttendanceTodayScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const AttendanceTodayScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveView<List<BoardRow>>(
    screenName: screen.spec.name,
    value: ref.watch(attendanceBoardProvider),
    onRetry: () => ref.invalidate(attendanceBoardProvider),
    sample: (_) => screenLayout(screen),
    builder: (context, rows, _) {
      // Step 1: count those who have clocked in and those who have not.
      final inCount = rows.where((r) => r.present).length;
      final absentCount = rows.length - inCount;
      return ScreenListView(
        children: [
          PurposeText(screen.spec.purpose),
          // Step 2: an empty scope shows a plain line; otherwise the totals first.
          if (rows.isEmpty) const IgongoListRow(title: 'No staff in your scope'),
          if (rows.isNotEmpty) IgongoListRow(title: 'In today: $inCount', subtitle: 'Not clocked in: $absentCount'),
          // Step 3: a link to the detail screen, where one person's clock events are picked and shown.
          IgongoListRow(
            title: "Look up one person's day",
            subtitle: 'Every clock-in and out today',
            leading: const Icon(Icons.manage_search_outlined),
            onTap: () => screen.open('S25-07'),
          ),
          // Step 4: one row per person, with their times when they have clocked in.
          for (final r in rows)
            IgongoListRow(
              title: r.name,
              subtitle: _subtitleOf(r),
              status: _statusOf(r),
              leading: Icon(r.present ? Icons.person_outline : Icons.person_off_outlined),
            ),
        ],
      );
    },
  );

  /// The second line: card number, department, then the times when present.
  String _subtitleOf(BoardRow r) {
    final who = [r.staffNumber, if (r.department != null) r.department!].join(' · ');
    final d = r.day;
    if (d == null) return who;
    final inText = d.firstIn == null ? '—' : timeText(d.firstIn!);
    return '$who · in $inText · ${d.hours}';
  }

  /// The chip word: Late, On site, Out, or Absent.
  String _statusOf(BoardRow r) {
    final d = r.day;
    if (d == null) return 'Absent';
    if (d.late) return 'Late';
    return d.onSite ? 'On site' : 'Out';
  }
}
