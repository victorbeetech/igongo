// The staff base pulse card: the red-bordered card under the header that shows
// whether the person is on shift, their name, their role and the hotel's time in
// Kampala. The shift state is read from the attendance status API.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../modules/m25_attendance/application/attendance_providers.dart';
import '../../../../../modules/m25_attendance/domain/attendance_status.dart';
import '../../../../../shared/session/session.dart';
import '../../../../../shared/theme/theme.dart';

/// Kampala runs on UTC+3 all year, with no daylight saving.
const _kampalaOffset = Duration(hours: 3);

/// The base pulse card for the signed-in [session] with [roleName] and [tileCount].
class StaffPulseCard extends ConsumerWidget {
  /// Creates the card.
  const StaffPulseCard({super.key, required this.session, required this.roleName, required this.tileCount});

  /// The signed-in person.
  final Session session;

  /// The role whose home this is.
  final String roleName;

  /// How many tiles the role shows.
  final int tileCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final status = ref.watch(attendanceStatusProvider);
    final now = DateTime.now().toUtc().add(_kampalaOffset);
    final time = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
      padding: const EdgeInsets.all(IgongoSpace.lg),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(IgongoRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: IgongoSpace.xs,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'STAFF BASE PULSE',
                  style: context.text.labelSmall?.copyWith(color: p.primary, letterSpacing: 1.2),
                ),
              ),
              // Step 1: the shift state from the API; loading and error states show a grey chip.
              _ShiftChip(status: status),
            ],
          ),
          Text(session.name, style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          Text(
            '$roleName • $tileCount Assigned Base Tiles',
            style: context.text.bodySmall?.copyWith(color: p.textMuted),
          ),
          const Divider(height: IgongoSpace.lg),
          // Step 2: the Kampala time, always shown.
          Align(
            alignment: Alignment.centerRight,
            child: Text('Kampala EAT: $time', style: context.text.labelMedium?.copyWith(color: p.primary)),
          ),
        ],
      ),
    );
  }
}

/// The shift chip: "Shift Active" when clocked in, "Off shift" when out, a loading or error note otherwise.
class _ShiftChip extends StatelessWidget {
  /// Creates the chip from the attendance status read.
  const _ShiftChip({required this.status});

  /// The async read of my attendance status.
  final AsyncValue<AttendanceStatus> status;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: loading shows a neutral note; a failed read says so rather than guessing.
    final (label, color) = status.when(
      loading: () => ('Checking shift…', p.textMuted),
      error: (_, _) => ('Shift unavailable', p.error),
      data: (s) => s.clockedIn ? ('Shift Active', p.success) : ('Off shift', p.textMuted),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(label, style: context.text.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
