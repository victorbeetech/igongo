// The three-way dining switch under the search row: Dine-in, Deli very and
// Takeaway. The chosen one sits on a white pill; the others sit on the soft
// surface. Its labels and icons follow the approved design.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';

/// One choice on the switch: the order type it stands for, its words and its icon.
class DiningOption {
  /// Creates an option for [type], shown as [label] with [icon].
  const DiningOption(this.type, this.label, this.icon);

  /// The order type word the choice stands for, such as 'dine_in'.
  final String type;

  /// The words on the segment.
  final String label;

  /// The icon before the words.
  final IconData icon;
}

/// The three options, in the design's order.
const diningOptions = [
  DiningOption('dine_in', 'Dine-in', Icons.table_restaurant_outlined),
  DiningOption('delivery', 'Deli very', Icons.delivery_dining_outlined),
  DiningOption('takeaway', 'Takeaway', Icons.takeout_dining_outlined),
];

/// The switch: a soft rounded track holding the three segments side by side.
class DiningModeSwitch extends StatelessWidget {
  /// Creates the switch; [selected] is the chosen order type and [onSelected] gets a tap.
  const DiningModeSwitch({super.key, required this.selected, required this.onSelected});

  /// The order type that is chosen.
  final String selected;

  /// Called with the order type of the segment that was tapped.
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: the soft track, with the segments laid out evenly across it.
    return Container(
      padding: const EdgeInsets.all(IgongoSpace.xs),
      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(IgongoRadius.pill)),
      child: Row(
        children: [
          // Step 2: one segment per option; the chosen one is white with a soft shadow.
          for (final option in diningOptions)
            Expanded(
              child: _Segment(option: option, chosen: option.type == selected, onTap: () => onSelected(option.type)),
            ),
        ],
      ),
    );
  }
}

/// One segment of the switch: its icon and words, tappable as a whole.
class _Segment extends StatelessWidget {
  /// Creates the segment for [option]; [chosen] paints it as the selected one.
  const _Segment({required this.option, required this.chosen, required this.onTap});

  /// The option this segment shows.
  final DiningOption option;

  /// Whether this segment is the chosen one.
  final bool chosen;

  /// Called when the segment is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: the tap area keeps the 44 pixel minimum height the app uses for touch.
    return Material(
      color: chosen ? p.surface : Colors.transparent,
      shape: const StadiumBorder(),
      elevation: chosen ? 1 : 0,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: IgongoTouch.minimum,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Step 2: the icon and the words, in red when chosen and muted otherwise.
              Icon(option.icon, size: 18, color: chosen ? p.primary : p.textMuted),
              const SizedBox(width: IgongoSpace.xs),
              Flexible(
                child: Text(
                  option.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelLarge?.copyWith(
                    fontWeight: chosen ? FontWeight.w700 : FontWeight.w500,
                    color: chosen ? p.primary : p.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
