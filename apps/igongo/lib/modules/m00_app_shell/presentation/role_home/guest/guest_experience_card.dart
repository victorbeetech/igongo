// One experience tile: the super admin's picture when set (under a red tint), else a brand-red
// gradient; the icon at the top and the name and its short line at the bottom.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import 'guest_experience.dart';

/// One tile of the experiences grid. [onTap] opens the tile's screen.
class GuestExperienceCard extends StatelessWidget {
  /// Creates the tile for [item].
  const GuestExperienceCard({super.key, required this.item, required this.onTap});

  /// The tile's words and icon.
  final GuestExperience item;

  /// Called when the tile is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: one button for screen readers, with the name and the line together.
    return Semantics(
      button: true,
      label: '${item.label}. ${item.subtitle}',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(IgongoRadius.md),
          child: Ink(
            // Step 1b: the red gradient fills the tile and rounds its corners.
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(IgongoRadius.md),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [p.primary, p.primaryDark],
              ),
              // Step 2: with a picture, it fills the tile under a red tint so the words read; a failed load keeps the red.
              image: item.imageUrl.isEmpty
                  ? null
                  : DecorationImage(
                      image: NetworkImage(item.imageUrl),
                      fit: BoxFit.cover,
                      onError: (_, _) {},
                      colorFilter: ColorFilter.mode(p.primaryDark, BlendMode.multiply),
                    ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(IgongoSpace.sm),
              // Step 3: the icon at the top, the words at the bottom, with space between.
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.icon, size: IgongoSpace.lg, color: p.onPrimary),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelMedium?.copyWith(color: p.onPrimary, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        item.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelSmall?.copyWith(color: p.onPrimary.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
