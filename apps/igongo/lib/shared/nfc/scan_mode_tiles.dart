// The NFC scan modes as rows on a staff home: one row per mode, each opening
// its scan screen. The server checks the person's permissions on every tap,
// so a role without a mode sees its refusal on the screen, not a hidden row.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/list_row/igongo_list_row.dart';
import 'scan_mode.dart';
import 'scan_mode_screen.dart';

/// The mode rows, one per [ScanMode].
class ScanModeTiles extends StatelessWidget {
  /// Creates the rows.
  const ScanModeTiles({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final mode in ScanMode.values)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
          child: IgongoListRow(
            title: 'Scan for ${mode.label.toLowerCase()}',
            subtitle: mode.help,
            leading: Icon(mode.icon),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ScanModeScreen(mode: mode))),
          ),
        ),
    ],
  );
}
