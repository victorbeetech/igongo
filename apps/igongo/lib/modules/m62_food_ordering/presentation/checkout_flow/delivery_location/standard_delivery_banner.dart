// The top banner on the delivery step: the standard delivery service, its
// price tag and the estimated arrival, all taken from the zone the guest picks.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';

/// A tinted banner describing the standard delivery service.
class StandardDeliveryBanner extends StatelessWidget {
  /// Creates the banner. [fee] is the delivery fee in shillings, and [minutes] the usual time on the road.
  const StandardDeliveryBanner({super.key, required this.fee, required this.minutes});

  /// The delivery fee in whole shillings. Zero shows as complimentary.
  final int fee;

  /// Usual minutes on the road for this zone, or zero when unknown.
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final free = fee == 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(IgongoRadius.lg),
        border: Border.all(color: palette.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(IgongoSpace.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step 1: a clock in a soft green disc.
            CircleAvatar(
              radius: 20,
              backgroundColor: palette.success.withValues(alpha: 0.2),
              child: Icon(Icons.timer_outlined, color: palette.success),
            ),
            const SizedBox(width: IgongoSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Step 2: the service name and its price tag.
                  Wrap(
                    spacing: IgongoSpace.sm,
                    runSpacing: IgongoSpace.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('Standard resort delivery', style: context.text.titleSmall),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: free ? palette.success : palette.accent,
                          borderRadius: BorderRadius.circular(IgongoRadius.pill),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: 2),
                          child: Text(
                            free ? 'Complimentary' : ugx(fee),
                            style: context.text.labelSmall?.copyWith(color: palette.onPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: IgongoSpace.xs),
                  // Step 3: the estimate, when the zone gives a time.
                  Text(
                    minutes > 0 ? 'Estimated arrival $minutes minutes' : 'Estimated arrival is set by the zone',
                    style: context.text.bodySmall?.copyWith(color: palette.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
