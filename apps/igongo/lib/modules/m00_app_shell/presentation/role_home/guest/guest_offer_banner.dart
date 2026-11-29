// The offer slot at the top of the guest home. Offers are not in the API yet (the super
// admin's offer banners are still to be built), so the slot shows an honest empty state
// in the design's shape. No sample offer is shown to anyone.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';

/// The empty offer slot: a brand-red card with the words "No offers running right now".
class GuestOfferBanner extends StatelessWidget {
  /// Creates the empty offer slot.
  const GuestOfferBanner({super.key});

  /// The slot's height, close to the design's banner.
  static const double _height = 200;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    // Step 1: one card, labelled for screen readers as a status line.
    return Semantics(
      container: true,
      label: 'No offers running right now',
      child: Container(
        height: _height,
        width: double.infinity,
        padding: const EdgeInsets.all(IgongoSpace.lg),
        decoration: BoxDecoration(
          color: p.primary,
          borderRadius: BorderRadius.circular(IgongoRadius.lg),
        ),
        // Step 2: the icon, then the words, at the bottom left like the design's copy.
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.local_offer_outlined, size: IgongoSpace.xl, color: p.onPrimary),
            const SizedBox(height: IgongoSpace.sm),
            Text(
              'No offers running right now',
              style: context.text.titleMedium?.copyWith(color: p.onPrimary, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: IgongoSpace.xxs),
            Text(
              'Check back soon for dining and stay offers.',
              style: context.text.bodySmall?.copyWith(color: p.onPrimary.withValues(alpha: 0.9)),
            ),
          ],
        ),
      ),
    );
  }
}
