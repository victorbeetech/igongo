// The Food tab's top bar, drawn as one row in the red bar under the status bar: a
// pin, the words "Ordering from" with the venue on screen, and a Switch button
// that opens the venue list. The empty Food design has no venue to switch, so it
// leaves Switch out (onSwitch is null there).

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';

/// The Food tab's red top bar with the venue and an optional Switch button.
class FoodTopBar extends StatelessWidget {
  /// Creates the bar for [venue]; [onSwitch] opens the venue list, or null to hide Switch.
  const FoodTopBar({super.key, required this.venue, this.onSwitch});

  /// The venue the order is for, shown under the caption.
  final String venue;

  /// Called when Switch is tapped; null hides the button.
  final VoidCallback? onSwitch;

  @override
  Widget build(BuildContext context) {
    // The palette gives the bar's red and the white text and icon colours.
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
              // Step 3: the Switch button, only when there is a venue list to open; 48 pixels tall at least.
              if (onSwitch != null)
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
