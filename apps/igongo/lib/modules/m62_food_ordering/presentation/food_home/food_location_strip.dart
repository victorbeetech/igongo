// The Food tab's location strip, drawn in the red bar under the status bar: a pin,
// the words "Ordering from" with the venue the order is for, and a Switch button
// that opens the venue list. It shows only the venue name from the menu API.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';

/// The red strip at the top of the Food tab.
class FoodLocationStrip extends StatelessWidget {
  /// Creates the strip for [venue]; [onSwitch] opens the venue list.
  const FoodLocationStrip({super.key, required this.venue, required this.onSwitch});

  /// The venue the order is for, shown under the caption.
  final String venue;

  /// Called when the Switch button is tapped.
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    // Step 1: the red bar sits under the status bar (SafeArea) and holds one row.
    return ColoredBox(
      color: p.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.xs, IgongoSpace.xs, IgongoSpace.xs),
          child: Row(
            children: [
              // Step 2: the pin, then the caption and the venue name, cut short with dots if it is long.
              Icon(Icons.location_on_outlined, size: 18, color: p.onPrimary),
              const SizedBox(width: IgongoSpace.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ordering from', style: text.labelSmall?.copyWith(color: p.onPrimary.withValues(alpha: 0.8))),
                    Text(
                      venue,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700, color: p.onPrimary),
                    ),
                  ],
                ),
              ),
              // Step 3: the Switch button; its tap target is at least 48 pixels tall.
              TextButton.icon(
                onPressed: onSwitch,
                icon: Icon(Icons.swap_horiz, size: 18, color: p.onPrimary),
                label: Text('Switch', style: text.labelLarge?.copyWith(color: p.onPrimary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
