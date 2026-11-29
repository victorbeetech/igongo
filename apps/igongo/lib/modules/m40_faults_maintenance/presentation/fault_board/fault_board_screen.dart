// S40-03 Fault board, live: every open fault in my scope, most urgent first,
// with its number, place, who it is given to and its status. Tapping one opens it.
// Signed out, the prototype design shows.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/format/ugx.dart';
import '../../../../shared/format/when.dart';
import '../../../../shared/live/live_view.dart';
import '../../../../shared/screens/parts/purpose_text.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/screens/screen_layout.dart';
import '../../../../shared/ui/list_row/igongo_list_row.dart';
import '../../application/fault_providers.dart';
import '../../domain/fault.dart';
import '../detail/fault_detail_screen.dart';

/// The priorities from most urgent to least; the board lists faults in this order.
const _urgentFirst = ['urgent', 'high', 'normal', 'low'];

/// A priority's place in the list: its index, or last when the priority is not known.
int _rank(String priority) {
  final i = _urgentFirst.indexOf(priority);
  return i < 0 ? _urgentFirst.length : i;
}

/// The fault board.
class FaultBoardScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const FaultBoardScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveView<List<Fault>>(
    screenName: screen.spec.name,
    value: ref.watch(faultBoardProvider),
    onRetry: () => ref.invalidate(faultBoardProvider),
    sample: (_) => screenLayout(screen),
    builder: (context, faults, _) {
      // Step 1: most urgent first; faults of the same urgency keep the API's order.
      final sorted = [...faults]..sort((a, b) => _rank(a.priority).compareTo(_rank(b.priority)));
      return RefreshIndicator(
        onRefresh: () => ref.refresh(faultBoardProvider.future),
        child: ScreenListView(
          children: [
            PurposeText(screen.spec.purpose),
            // Step 2: nothing open is a good state, so say so plainly.
            if (sorted.isEmpty) const IgongoListRow(title: 'No open faults', subtitle: 'Everything is fixed for now.'),
            // Step 3: one row per open fault.
            for (final f in sorted)
              IgongoListRow(
                title: '${f.number} · ${f.title}',
                subtitle: [
                  statusWords(f.priority),
                  if (f.location != null) f.location!,
                  dayTime(f.createdAt),
                  f.assignedTo ?? 'Not assigned',
                ].join(' · '),
                status: statusWords(f.status),
                onTap: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FaultDetailScreen(id: f.id))),
              ),
          ],
        ),
      );
    },
  );
}
