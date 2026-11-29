// The bar over the top of the dish page, as in the design: a round Back button
// on the left and the page title "Dish Details" beside it. The title is fixed,
// so the bar reads the same wherever the guest has scrolled.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import 'dish_glass_frame.dart';

/// The floating top bar: Back, then the title.
class DishTopBar extends StatelessWidget {
  /// Creates the bar; [onBack] goes back to the menu.
  const DishTopBar({super.key, required this.onBack});

  /// Goes back to the menu.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    // The palette gives the text and border colours used on the bar.
    final palette = context.palette;
    // The bar has its own background, so scrolled content never shows through the title.
    return ColoredBox(
      color: palette.background,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg, vertical: IgongoSpace.sm),
          child: Row(
            children: [
              // Step 1: Back, in a round frame.
              DishGlassFrame(
                child: BackButton(color: palette.text, onPressed: onBack),
              ),
              const SizedBox(width: IgongoSpace.md),
              // Step 2: the page title, in the brand heading face from the theme.
              Expanded(
                child: Text(
                  'Dish Details',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium?.copyWith(color: palette.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
