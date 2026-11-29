// A round white icon button for the Bookings title row (receipts and history).
// It keeps a 48 pixel touch target around a 36 pixel circle.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';

/// A round icon button with a tooltip and a screen-reader label.
class HeaderRoundButton extends StatelessWidget {
  /// Creates the button.
  const HeaderRoundButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  /// The icon in the circle.
  final IconData icon;

  /// The words shown on long press and read by screen readers.
  final String tooltip;

  /// What the tap does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          // Step 1: a 48 pixel tap area (the accessibility minimum), with the visible circle centred in it.
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: p.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.border),
                ),
                child: SizedBox(width: 36, height: 36, child: Icon(icon, size: IgongoSpace.lg, color: p.text)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
