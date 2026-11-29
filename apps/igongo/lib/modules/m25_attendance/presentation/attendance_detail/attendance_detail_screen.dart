// S25-07 Attendance detail, live: pick a person, then see every clock-in and
// clock-out they made today, with the time, the station and any late mark.
// Signed out, the prototype design shows.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/live/live_view.dart';
import '../../../../shared/screens/parts/purpose_text.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/screens/screen_layout.dart';
import '../../../../shared/session/session_controller.dart';
import '../../../../shared/staff/staff_picker_field.dart';
import '../../../../shared/ui/list_row/igongo_list_row.dart';
import '../../application/attendance_board_providers.dart';
import '../../domain/clock_event.dart';
import '../clock_in/time_text.dart';

/// Attendance detail: the person chosen above, and their clock events today.
class AttendanceDetailScreen extends ConsumerStatefulWidget {
  /// Creates the screen for [screen].
  const AttendanceDetailScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  ConsumerState<AttendanceDetailScreen> createState() => _AttendanceDetailScreenState();
}

class _AttendanceDetailScreenState extends ConsumerState<AttendanceDetailScreen> {
  /// The staff ID picked, or null until someone is chosen.
  String? _staffId;

  @override
  Widget build(BuildContext context) {
    // Signed out, show the approved design.
    if (ref.watch(sessionProvider).valueOrNull == null) return screenLayout(widget.screen);
    final events = _staffId == null ? null : ref.watch(personEventsProvider(_staffId!));
    return ScreenListView(
      children: [
        PurposeText(widget.screen.spec.purpose),
        // Step 1: the person to look at, from the staff list.
        StaffPickerField(label: 'Person', value: _staffId, onChanged: (v) => setState(() => _staffId = v)),
        // Step 2: nothing picked yet, so say what to do.
        if (events == null)
          const IgongoListRow(title: 'Pick a person', subtitle: 'Their clock-ins and outs today show here.'),
        // Step 3: the person's events, as live data with the designed states.
        if (events != null)
          LiveView<List<ClockEvent>>(
            screenName: widget.screen.spec.name,
            value: events,
            onRetry: () => ref.invalidate(personEventsProvider(_staffId!)),
            sample: (_) => const SizedBox.shrink(),
            builder: (context, list, _) => Column(
              children: [
                // An empty day: the person has not clocked in today.
                if (list.isEmpty) const IgongoListRow(title: 'No clock events today'),
                // One row per clock event, in the order the API gives them.
                for (final e in list)
                  IgongoListRow(
                    title: e.isIn ? 'Clock in ${timeText(e.at)}' : 'Clock out ${timeText(e.at)}',
                    subtitle: e.station,
                    status: e.late ? 'Late' : (e.isIn ? 'In' : 'Out'),
                    leading: Icon(e.isIn ? Icons.login_outlined : Icons.logout_outlined),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
