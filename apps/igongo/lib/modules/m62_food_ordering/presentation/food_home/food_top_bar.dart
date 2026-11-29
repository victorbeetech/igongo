// The Food tab's top bar, drawn to the approved design: a round restaurant badge,
// the venue the order is for (the caption shows where the venue is when the
// server sends it), and a round button for past orders on the right. The bar
// sits under the status bar and uses the app's own colours and text sizes.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';

/// The bar's side padding (design: 20 pixels from each edge).
const double kFoodBarPadding = 20;

/// The round badge and the round history button, both 36 pixels across in the design.
const double kFoodBarCircle = 36;

/// The Food tab's top bar.
class FoodTopBar extends StatelessWidget {
  /// Creates the bar for [venue]; [location] is the hotel's address line (null or empty hides it);
  /// [onHistory] opens past orders, or null to hide the button.
  const FoodTopBar({super.key, required this.venue, this.location, this.onHistory});

  /// The venue the order is for, shown under the caption.
  final String venue;

  /// The hotel's address from the admin, shown with a pin above the venue name; null when none is set.
  final String? location;

  /// Called when the history button is tapped; null hides the button.
  final VoidCallback? onHistory;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    // Step 1: the bar, with the status bar's space kept clear above it.
    return ColoredBox(
      color: p.surfaceAlt,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: IgongoTouch.preferred + IgongoSpace.lg,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: kFoodBarPadding),
            child: Row(
              children: [
                // Step 2: the round restaurant badge in the app's primary colour.
                Container(
                  width: kFoodBarCircle,
                  height: kFoodBarCircle,
                  decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
                  child: Icon(Icons.restaurant, size: 18, color: p.onPrimary),
                ),
                const SizedBox(width: IgongoSpace.md),
                // Step 3: the location (a pin and the hotel's address) above the venue name; both are cut short if long.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (location != null && location!.isNotEmpty)
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 14, color: p.textMuted),
                            const SizedBox(width: IgongoSpace.xxs),
                            Expanded(
                              child: Text(
                                location!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: text.labelSmall?.copyWith(color: p.textMuted),
                              ),
                            ),
                          ],
                        ),
                      Text(
                        venue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: p.text),
                      ),
                    ],
                  ),
                ),
                // Step 4: the round past-orders button, only when it can open.
                if (onHistory != null)
                  Material(
                    color: p.surfaceAlt,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onHistory,
                      child: SizedBox(
                        width: kFoodBarCircle,
                        height: kFoodBarCircle,
                        child: Icon(Icons.history, size: 20, color: p.textMuted),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
