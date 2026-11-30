// The eight base tiles, in the order the staff base role gives them. Each tile
// reads its subtitle and tag from the real API (attendance, notices, pay) and
// shows a plain note when that data is still loading, failed, or not yet wired.
// Nothing here is sample data.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/catalog/catalog.dart';
import '../../../../m25_attendance/application/attendance_providers.dart';
import '../../../../m25_attendance/domain/attendance_status.dart';
import '../../../../m29_earnings_statements/application/earnings_providers.dart';
import '../../../../m29_earnings_statements/domain/earnings_statement.dart';
import '../../../../m49_notice_board/application/notice_providers.dart';
import '../../../../m49_notice_board/domain/board_page.dart';
import '../../../../../shared/screens/home/tile_grid.dart';
import 'staff_base_tile.dart';

/// The staff base tiles, two to a row, opening each tile's screen through [onOpen].
class StaffBaseTiles extends ConsumerWidget {
  /// Creates the tile grid for [tiles], in the role's order.
  const StaffBaseTiles({super.key, required this.tiles, required this.onOpen});

  /// The role's tiles, in order.
  final List<RoleTile> tiles;

  /// Opens a tile's screen by its ID.
  final void Function(String screenId) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TileGrid(
    children: [for (final tile in tiles) _build(ref, tile)],
  );

  /// Builds one tile from its screen ID, reading the data that tile needs.
  StaffBaseTile _build(WidgetRef ref, RoleTile tile) {
    final open = () => onOpen(tile.screenId);
    switch (tile.screenId) {
      // Step 1: clock-in status, from the attendance status read.
      case 'S25-03':
        final status = ref.watch(attendanceStatusProvider);
        return StaffBaseTile(
          icon: Icons.schedule,
          title: tile.label,
          subtitle: _readOr(status, _clockSubtitle),
          tag: status.valueOrNull == null ? null : (status.valueOrNull!.clockedIn ? 'ON DUTY' : 'OFF DUTY'),
          onTap: open,
        );
      // Step 2: notices, with the unread count and a dot when something is new.
      case 'S49-01':
        final board = ref.watch(boardProvider);
        final unread = _unreadCount(board.valueOrNull);
        return StaffBaseTile(
          icon: Icons.campaign_outlined,
          title: tile.label,
          subtitle: _readOr(board, (b) => _unreadCount(b) == 0 ? 'No new updates' : '$unread unread update${unread == 1 ? '' : 's'}'),
          dot: unread > 0,
          onTap: open,
        );
      // Step 3: payslips, locked behind a PIN, with the latest period.
      case 'S29-01':
        final statement = ref.watch(myStatementProvider);
        return StaffBaseTile(
          icon: Icons.lock_outline,
          title: tile.label,
          subtitle: _readOr(statement, _payslipSubtitle),
          tag: 'PIN PROTECT',
          onTap: open,
        );
      // Step 4: the report-a-fault and client-view tiles open fixed screens, so their words are the design's copy.
      case 'S40-01':
        return StaffBaseTile(
          icon: Icons.warning_amber_outlined,
          title: tile.label,
          subtitle: 'Photo & place report',
          tag: 'MAINT',
          onTap: open,
        );
      case 'S00-23':
        return StaffBaseTile(
          icon: Icons.swap_horiz,
          title: tile.label,
          subtitle: 'View guest portal',
          tag: 'GUEST APP',
          onTap: open,
        );
      // Step 5: tasks, shifts and leave have no read wired yet, so they say so plainly.
      default:
        return StaffBaseTile(
          icon: _iconFor(tile.screenId),
          title: tile.label,
          subtitle: 'Not available yet',
          onTap: open,
        );
    }
  }

  /// The subtitle for a read: a short note while loading or on failure, else [ok] of its value.
  static String _readOr<T>(AsyncValue<T> value, String Function(T) ok) => value.when(
    loading: () => 'Checking…',
    error: (_, _) => 'Not available right now',
    data: ok,
  );

  /// "In at HH:MM" when clocked in today, else a plain note.
  static String _clockSubtitle(AttendanceStatus s) {
    final first = s.today?.firstIn;
    if (first == null) return 'Not clocked in today';
    return 'In at ${_hhmm(first)}';
  }

  /// The payslip subtitle: the latest period, or a note when there are none yet.
  static String _payslipSubtitle(EarningsStatement s) =>
      s.payslips.isEmpty ? 'No payslips yet' : '${s.payslips.first.period} ready';

  /// How many posts the person has not read yet.
  static int _unreadCount(BoardPage? board) => board == null ? 0 : board.posts.where((p) => !p.readByMe).length;

  /// Hours and minutes with two digits each.
  static String _hhmm(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// The icon for a tile whose data is not wired yet.
  static IconData _iconFor(String screenId) => switch (screenId) {
    'S26-02' => Icons.calendar_today_outlined,
    'S42-01' => Icons.assignment_outlined,
    'S27-01' => Icons.event_busy_outlined,
    _ => Icons.apps,
  };
}
