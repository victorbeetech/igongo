// The photos of one dish: one photo shows alone; several swipe sideways, with
// a dot for each photo and the current one filled in.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/theme/theme.dart';
import '../../../../shared/ui/photo/photo_slot.dart';

/// The swipeable gallery at the top of the dish page.
class DishGallery extends StatefulWidget {
  /// Creates the gallery for [photoUrls] (empty shows the placeholder), [height] tall.
  const DishGallery({super.key, required this.photoUrls, required this.height});

  /// The photos' addresses, in the order to show them.
  final List<String> photoUrls;

  /// The gallery's height in logical pixels.
  final double height;

  @override
  State<DishGallery> createState() => _DishGalleryState();
}

class _DishGalleryState extends State<DishGallery> {
  /// Controls which photo is on screen.
  final PageController _controller = PageController();

  /// The index of the photo on screen, for the dots.
  int _page = 0;

  @override
  void dispose() {
    // Release the controller when the page closes.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final urls = widget.photoUrls;
    // Step 1: no photo or one photo needs no swiping and no dots.
    if (urls.length <= 1) {
      return PhotoSlot(
        width: double.infinity,
        height: widget.height,
        asset: urls.isEmpty ? null : urls.first,
        icon: Icons.restaurant_outlined,
      );
    }
    // Step 2: several photos swipe, with a dot for each.
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: urls.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) => Semantics(
            label: 'Photo ${i + 1} of ${urls.length}',
            child: PhotoSlot(
              width: double.infinity,
              height: widget.height,
              asset: urls[i],
              icon: Icons.restaurant_outlined,
            ),
          ),
        ),
        // Step 3: the dots, above the badges at the bottom of the photo.
        Positioned(
          left: 0,
          right: 0,
          bottom: IgongoSpace.xxl,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < urls.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 14 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _page ? palette.primary : palette.surface.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
