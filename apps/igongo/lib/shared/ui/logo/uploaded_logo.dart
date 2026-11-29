// The app's logo on the header, welcome and sign-in screens: the super admin's
// uploaded logo when there is one, otherwise the built-in logo. The splash keeps the
// built-in logo (it shows before any data loads).

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../content/application/content_providers.dart';
import 'igongo_logo.dart';

/// The uploaded logo, or the built-in [IgongoLogo] while none is set, while it loads, or if it cannot load.
class UploadedLogo extends ConsumerWidget {
  /// Creates a logo of the given [shape] and [height]. Set [onRed] on Igongo red for the built-in logo.
  const UploadedLogo({super.key, this.shape = LogoShape.mark, this.height = 40, this.onRed = false});

  /// Which layout the built-in logo uses.
  final LogoShape shape;

  /// The logo height in logical pixels.
  final double height;

  /// Whether the built-in logo sits on Igongo red.
  final bool onRed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: the built-in logo, which shows whenever there is no uploaded one.
    final builtIn = IgongoLogo(shape: shape, height: height, onRed: onRed);
    final url = ref.watch(guestContentProvider).valueOrNull?.logoUrl;
    if (url == null || url.isEmpty) return builtIn;
    // Step 2: the uploaded logo, scaled to the same height; if it cannot load, the built-in logo shows.
    return Image.network(
      url,
      height: height,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => builtIn,
    );
  }
}
