// The spice picker on the dish page: three equal segments (Not Spicy, Mild,
// Hot Chili) with an icon each. The picked one is filled. It is a guest
// preference, so it needs no menu data and goes into the kitchen note.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import '../../domain/spice_level.dart';
import 'dish_badge.dart';

/// The heat picker: [picked] is filled, and [onPick] runs with the tapped level.
class DishSpicePicker extends StatelessWidget {
  /// Creates the picker.
  const DishSpicePicker({super.key, required this.picked, required this.onPick});

  /// The level the guest has picked.
  final SpiceLevel picked;

  /// Runs with the level the guest taps.
  final ValueChanged<SpiceLevel> onPick;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Container(
      padding: const EdgeInsets.all(IgongoSpace.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step 1: the heading and the helper, with Optional on the right.
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Spice Preference', style: text.titleSmall),
                    Text('Tailor heat level', style: text.bodySmall),
                  ],
                ),
              ),
              DishBadge(label: 'Optional', background: palette.surfaceAlt, foreground: palette.textMuted),
            ],
          ),
          const SizedBox(height: IgongoSpace.md),
          // Step 2: one segment per level, each the same width.
          Row(
            children: [
              for (final level in SpiceLevel.values) ...[
                if (level != SpiceLevel.values.first) const SizedBox(width: IgongoSpace.sm),
                Expanded(
                  child: _Segment(level: level, selected: level == picked, onTap: () => onPick(level)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// One heat level: its icon and name, filled when picked.
class _Segment extends StatelessWidget {
  const _Segment({required this.level, required this.selected, required this.onTap});

  /// The level this segment stands for.
  final SpiceLevel level;

  /// True when this level is picked.
  final bool selected;

  /// Runs when the segment is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = selected ? palette.onPrimary : palette.text;
    return Material(
      color: selected ? palette.primary : palette.surfaceAlt,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(IgongoRadius.md)),
      child: InkWell(
        borderRadius: BorderRadius.circular(IgongoRadius.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: IgongoTouch.minimum * 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(_iconFor(level), color: foreground, size: IgongoSpace.lg),
              const SizedBox(height: IgongoSpace.xxs),
              Text(level.label, style: context.text.labelLarge?.copyWith(color: foreground)),
            ],
          ),
        ),
      ),
    );
  }

  /// The icon for [level]: a leaf for none, one flame for mild, two for hot.
  static IconData _iconFor(SpiceLevel level) => switch (level) {
    SpiceLevel.notSpicy => Icons.eco_outlined,
    SpiceLevel.mild => Icons.local_fire_department_outlined,
    SpiceLevel.hot => Icons.whatshot_outlined,
  };
}
