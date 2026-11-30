// One tile on the staff base home, as the Everyone base portal design shows it:
// a soft red icon square with an optional tag at the top right, then the title
// and a one-line subtitle. Tapping opens the tile's screen.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/card/igongo_card.dart';

/// One base tile: its [icon], [title], [subtitle], an optional [tag] and [dot] alert.
class StaffBaseTile extends StatelessWidget {
  /// Creates the tile.
  const StaffBaseTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.tag,
    this.dot = false,
    this.onTap,
  });

  /// The tile's icon, shown in the soft red square.
  final IconData icon;

  /// The tile's title.
  final String title;

  /// The one-line subtitle under the title.
  final String subtitle;

  /// A short tag at the top right, such as "ON DUTY". Hidden when null.
  final String? tag;

  /// True when the tile has something new: a small red dot shows.
  final bool dot;

  /// Called when the tile is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return IgongoCard(
      onTap: onTap,
      padding: const EdgeInsets.all(IgongoSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: IgongoSpace.sm,
        children: [
          // Step 1: the icon square, with the tag and the alert dot on the right.
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(IgongoSpace.sm),
                decoration: BoxDecoration(color: p.primaryContainer, borderRadius: BorderRadius.circular(IgongoRadius.sm)),
                child: Icon(icon, size: 20, color: p.primary),
              ),
              const Spacer(),
              if (dot) Container(width: 8, height: 8, decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle)),
              if (tag != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    border: Border.all(color: p.border),
                    borderRadius: BorderRadius.circular(IgongoRadius.sm),
                  ),
                  child: Text(tag!, style: context.text.labelSmall?.copyWith(color: p.textMuted, fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          // Step 2: the title and the subtitle, both allowed to wrap onto two lines.
          Text(title, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700), maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(subtitle, style: context.text.bodySmall?.copyWith(color: p.textMuted), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
