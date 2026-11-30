// S25-06 On site now, live: everyone in my scope whose last clock today was an "in".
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

/// On site now.
class OnSiteScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const OnSiteScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveView<List<BoardRow>>(
    screenName: screen.spec.name,
    value: ref.watch(onSiteProvider),
    onRetry: () => ref.invalidate(onSiteProvider),
    sample: (_) => screenLayout(screen),
    builder: (context, rows, _) => ScreenListView(
      children: [
        PurposeText(screen.spec.purpose),
        // Step 1: nobody on site is a normal state, so say so plainly.
        if (rows.isEmpty) const IgongoListRow(title: 'Nobody is on site right now'),
        // Step 2: one row per person on site, with the time they came in.
        for (final r in rows)
          IgongoListRow(
            title: r.name,
            subtitle: _subtitleOf(r),
            status: r.day?.late == true ? 'Late' : 'On site',
            leading: const Icon(Icons.login_outlined),
          ),
      ],
    ),
  );

  /// Card number, department, then the first in time.
  String _subtitleOf(BoardRow r) {
    final who = [r.staffNumber, if (r.department != null) r.department!].join(' · ');
    final first = r.day?.firstIn;
    return first == null ? who : '$who · in ${timeText(first)}';
  }
}
