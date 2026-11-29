// The "Add new room, suite, or outdoor spot" button under the places: a full
// width tonal button that opens the add-place sheet.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';

/// A full-width tonal button with a location icon and the label.
class AddPlaceButton extends StatelessWidget {
  /// Creates the button.
  const AddPlaceButton({super.key, required this.onTap});

  /// Called when the guest taps it.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.surfaceAlt,
      borderRadius: BorderRadius.circular(IgongoRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_location_alt_outlined, size: 20, color: palette.primary),
              const SizedBox(width: IgongoSpace.sm),
              Flexible(
                child: Text(
                  'Add new room, suite, or outdoor spot',
                  style: context.text.labelLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
