// The top of the dish page: the dish photo, a Chef's Signature badge (a
// the prep-time badge, and a
// soft fade at the bottom that melts into the page behind the overview card.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import 'dish_badge.dart';
import 'dish_gallery.dart';

/// The photo at the top of the dish page.
class DishHero extends StatelessWidget {
  /// Creates the hero for a dish with [photoUrls] (empty shows the placeholder) and [prepMinutes] (0 hides the prep badge).
  const DishHero({super.key, required this.photoUrls, required this.prepMinutes, required this.height, this.calories});

  /// The dish's photos' addresses, in gallery order; empty shows the placeholder.
  final List<String> photoUrls;

  /// Minutes to prepare; the badge is hidden when zero.
  final int prepMinutes;

  /// Kilocalories per portion, shown beside the prep time; null when the menu has none.
  final int? calories;

  /// The photo's height in logical pixels.
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Step 1: the photos (swipeable when there are several), or the placeholder box.
          DishGallery(photoUrls: photoUrls, height: height),
          // Step 2: a soft fade from the photo into the page colour.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: IgongoSpace.xxl * 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [palette.background.withValues(alpha: 0), palette.background],
                ),
              ),
            ),
          ),
          // Step 3: the prep time and calories badge, only when the menu has either for this dish.
          if (prepMinutes > 0 || calories != null)
            Positioned(
              right: IgongoSpace.lg,
              bottom: IgongoSpace.lg,
              child: DishBadge(
                label: [
                  if (prepMinutes > 0) 'Prep: $prepMinutes mins',
                  if (calories != null) '$calories kcal',
                ].join(' • '),
                icon: Icons.schedule,
                background: palette.surface.withValues(alpha: 0.92),
                foreground: palette.text,
                border: palette.border,
              ),
            ),
        ],
      ),
    );
  }
}
