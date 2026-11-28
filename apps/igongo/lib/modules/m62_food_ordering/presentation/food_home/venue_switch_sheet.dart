// The venue list that opens from the Food tab's Switch button. Each row is a real
// venue from the menu API, and the one the order is for is ticked. Tapping a
// venue makes it the venue for the order and closes the sheet.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import '../../domain/outlet.dart';

/// The bottom sheet that lets the guest pick the venue to order from.
class VenueSwitchSheet extends StatelessWidget {
  /// Creates the sheet for [venues]; [selected] is the venue key the order is for, and [onPick] gets the key picked.
  const VenueSwitchSheet({super.key, required this.venues, required this.selected, required this.onPick});

  /// The venues that take app orders.
  final List<Outlet> venues;

  /// The key of the venue the order is for now.
  final String selected;

  /// Called with the key of the venue the guest picked.
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    // Step 1: the sheet title, then the list; the list scrolls when there are many venues or the text is large.
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.lg, IgongoSpace.lg, IgongoSpace.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Choose a venue', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: IgongoSpace.sm),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  // Step 2: one row per venue; the chosen one has a red tick.
                  for (final v in venues)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(v.name, style: text.bodyLarge),
                      trailing: v.key == selected ? Icon(Icons.check_circle, color: p.primary) : null,
                      onTap: () {
                        // Step 3: tell the screen which venue was picked, then close the sheet.
                        onPick(v.key);
                        Navigator.of(context).pop();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
