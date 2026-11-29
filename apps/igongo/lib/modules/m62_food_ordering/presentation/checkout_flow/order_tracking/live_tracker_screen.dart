// The live order tracker: where a delivery is, read from the tracking API for
// one order. It shows the rider, the minutes and the code to give the rider,
// with its own loading, error and empty states. Nothing here is sample data.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../application/orders_providers.dart';
import '../../../domain/delivery_track.dart';
import '../checkout_app_bar.dart';

/// The live tracker screen for one order, by its [orderId].
class LiveTrackerScreen extends ConsumerWidget {
  /// Creates the tracker for [orderId].
  const LiveTrackerScreen({super.key, required this.orderId});

  /// The order to track.
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    // Step 1: read the tracking for this order; it refreshes when the guest comes back.
    final track = ref.watch(trackProvider(orderId));
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Track your order'),
      body: track.when(
        // Step 2: loading shows a spinner in the middle of the screen.
        loading: () => const Center(child: CircularProgressIndicator()),
        // Step 3: an error shows the message and a retry button.
        error: (e, _) => _Message(
          text: 'Could not load your order.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(trackProvider(orderId)),
        ),
        // Step 4: the tracking itself; the rider and code lines show their own notes when not set.
        data: (t) => _TrackBody(track: t),
      ),
    );
  }
}

/// The tracking content: status, rider, minutes and the rider code.
class _TrackBody extends StatelessWidget {
  /// Creates the body for [track].
  const _TrackBody({required this.track});

  /// The tracking to show.
  final DeliveryTrack track;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.all(IgongoSpace.lg),
      children: [
        // Step 4a: the status, as the API sends it.
        Text(track.status, style: context.text.headlineSmall?.copyWith(fontFamily: IgongoFonts.brand)),
        const SizedBox(height: IgongoSpace.lg),
        // Step 4b: minutes on the road, when the zone gives them.
        if (track.minutes > 0)
          Text('About ${track.minutes} minutes', style: context.text.bodyLarge)
        else
          Text('Time set by the zone', style: context.text.bodyMedium?.copyWith(color: palette.textMuted)),
        const SizedBox(height: IgongoSpace.md),
        // Step 4c: the rider, once one is assigned.
        if (track.riderName != null)
          Text('Rider: ${track.riderName}', style: context.text.bodyMedium)
        else
          Text('A rider has not been assigned yet.', style: context.text.bodyMedium?.copyWith(color: palette.textMuted)),
        const SizedBox(height: IgongoSpace.lg),
        // Step 4d: the code to give the rider at the door.
        if (track.code.isNotEmpty)
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(IgongoRadius.lg),
              border: Border.all(color: palette.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(IgongoSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Code for the rider', style: context.text.labelMedium?.copyWith(color: palette.textMuted)),
                  const SizedBox(height: IgongoSpace.xs),
                  Text(track.code, style: context.text.headlineMedium),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A centred message with one action button, for the error state.
class _Message extends StatelessWidget {
  /// Creates the message.
  const _Message({required this.text, required this.actionLabel, required this.onAction});

  /// The message to show.
  final String text;

  /// The button label.
  final String actionLabel;

  /// Called when the button is tapped.
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(IgongoSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: context.text.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: IgongoSpace.md),
            IgongoButton(label: actionLabel, icon: Icons.refresh, onPressed: onAction),
          ],
        ),
      ),
    );
  }
}
