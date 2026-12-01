// One slide of the hero carousel, filled from a banner the super admin set: the banner's
// picture (a brand-red fill when there is none or it fails to load), a dark gradient for
// the text, the "Featured" badge at the top left, the title and subtitle at the bottom
// left, and a red pill button with an arrow under them, as the design shows.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/api/api_config.dart';
import '../../../../../shared/hotel/domain/hotel_content_item.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/text/limited_text.dart';

/// The badge words on every slide (the design's badge; the banner has no tag of its own yet).
const _badgeLabel = 'Featured';

/// The words on the pill button under each slide.
const _buttonLabel = 'Explore';

/// One banner as a full-size slide. [onTap] runs the slide's button.
class GuestHeroSlide extends StatelessWidget {
  /// Creates the slide for [banner].
  const GuestHeroSlide({super.key, required this.banner, required this.onTap});

  /// The super admin's banner shown on this slide.
  final HotelContentItem banner;

  /// Called when the slide's button is tapped.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: the banner's picture from the files API, or the brand-red fill when it has none.
    final hasPicture = banner.imageFileId.isNotEmpty;
    // A bundled picture is stored as an asset path, such as assets/photos/....
    final isBundled = banner.imageFileId.startsWith('assets/');
    final fill = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.primary, p.primaryDark],
        ),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // Step 1b: a bundled picture (an asset path) is read from the app; an uploaded one from the API.
        if (isBundled)
          Image.asset(banner.imageFileId, fit: BoxFit.cover, errorBuilder: (_, _, _) => fill)
        else if (hasPicture)
          Image.network(
            '$igongoApiUrl/api/files/${banner.imageFileId}',
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fill,
          )
        else
          fill,
        // Step 2: a dark gradient from the bottom, so the text reads on any picture.
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [p.primaryDark.withValues(alpha: 0), p.primaryDark.withValues(alpha: 0.9)],
            ),
          ),
        ),
        // Step 3: the badge at the top left.
        Positioned(
          top: IgongoSpace.md,
          left: IgongoSpace.md,
          child: DecoratedBox(
            decoration: BoxDecoration(color: p.primary, borderRadius: BorderRadius.circular(IgongoRadius.pill)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: IgongoSpace.xxs),
              child: Text(
                _badgeLabel,
                style: context.text.labelSmall?.copyWith(color: p.onPrimary, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
        // Step 4: the title (two lines at most) and the subtitle (three at most), then the button.
        Positioned(
          left: IgongoSpace.md,
          right: IgongoSpace.md,
          bottom: IgongoSpace.xl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LimitedText(
                banner.title,
                maxLines: 2,
                style: context.text.titleMedium?.copyWith(color: p.onPrimary, fontWeight: FontWeight.w700),
              ),
              if (banner.subtitle.isNotEmpty) ...[
                const SizedBox(height: IgongoSpace.xxs),
                LimitedText(
                  banner.subtitle,
                  maxLines: 3,
                  style: context.text.bodySmall?.copyWith(color: p.onPrimary),
                ),
              ],
              const SizedBox(height: IgongoSpace.sm),
              // Step 4a: the red pill button with an arrow, as the design shows.
              FilledButton.icon(
                onPressed: onTap,
                icon: const Icon(Icons.arrow_forward, size: IgongoSpace.md),
                label: Text(_buttonLabel, style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                style: FilledButton.styleFrom(
                  backgroundColor: p.primary,
                  foregroundColor: p.onPrimary,
                  minimumSize: const Size(0, IgongoTouch.minimum),
                  shape: const StadiumBorder(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
