// The big picture slideshow at the top of the Bookings home: the hotel, the
// spa, the restaurant and the other services, sliding from one to the next, with page dots. The
// pictures are placeholders where the hotel has not sent one yet.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../content/application/content_providers.dart';
import '../../content/domain/guest_banner.dart';
import '../../theme/theme.dart';
import '../../ui/bar/wavy_bottom_clipper.dart';
import '../../ui/photo/photo_slot.dart';
import '../../ui/slides/auto_slides.dart';

/// The Bookings home hero: the super admin's banners as a slideshow.
/// With no banner yet, one plain placeholder shows (no demo pictures).
class BookingHero extends ConsumerStatefulWidget {
  /// Creates the hero, [height] tall in all, status bar included (the picture runs under the clock).
  const BookingHero({super.key, this.height = 215});

  /// The hero's total height.
  final double height;

  @override
  ConsumerState<BookingHero> createState() => _BookingHeroState();
}

class _BookingHeroState extends ConsumerState<BookingHero> {
  /// The slide showing now (for the dots).
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    // Step 1: the active banners from the super admin, as their picture addresses (one null placeholder when empty).
    final banners = ref.watch(guestContentProvider).value?.banners ?? const <GuestBanner>[];
    final slides = banners.isEmpty ? const <String?>[null] : [for (final b in banners) b.imageUrl];
    final p = context.palette;
    return ClipPath(
      // The bottom edge is a soft wave, so the cream page curves up into the picture.
      clipper: const WavyBottomClipper(),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AutoSlides(
              height: widget.height,
              onPageChanged: (i) => setState(() => _index = i),
              slides: [
                for (final url in slides) PhotoSlot(width: double.infinity, height: double.infinity, asset: url),
              ],
            ),
            // The page dots, centred above the wave: the slide showing is red, the others white.
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: IgongoSpace.lg),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: IgongoSpace.xs,
                  children: [
                    for (var i = 0; i < slides.length; i++)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i == _index ? p.primary : p.surface,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
