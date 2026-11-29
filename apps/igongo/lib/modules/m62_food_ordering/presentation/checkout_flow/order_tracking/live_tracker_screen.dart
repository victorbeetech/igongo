// The live order tracker, laid out as the design: a tracking-reference card,
// a status hero with the minutes, the live steps as a timeline, the rider card
// with the code to give at the door. Everything comes from the tracking API for
// one order; the parts the API does not send are left out, not invented.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../application/orders_providers.dart';
import '../../../domain/delivery_track.dart';
import '../checkout_app_bar.dart';
import '../checkout_section_card.dart';

/// The live tracker screen for one order, by its [orderId].
class LiveTrackerScreen extends ConsumerWidget {
  /// Creates the tracker for [orderId].
  const LiveTrackerScreen({super.key, required this.orderId});

  /// The order to track.
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    // Step 1: read the tracking for this order.
    final track = ref.watch(trackProvider(orderId));
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Live Tracker'),
      body: track.when(
        // Step 2: loading shows a spinner in the middle of the screen.
        loading: () => const Center(child: CircularProgressIndicator()),
        // Step 3: an error shows the message and a retry button.
        error: (e, _) => _Message(
          text: 'Could not load your order.',
          actionLabel: 'Try again',
          onAction: () => ref.invalidate(trackProvider(orderId)),
        ),
        // Step 4: the tracking itself.
        data: (t) => _TrackBody(orderId: orderId, track: t),
      ),
    );
  }
}

/// The tracking content, in the design's order.
class _TrackBody extends StatelessWidget {
  /// Creates the body.
  const _TrackBody({required this.orderId, required this.track});

  /// The order's id, shown as the tracking reference.
  final String orderId;

  /// The tracking to show.
  final DeliveryTrack track;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final step = _stepFor(track.status);
    return ListView(
      padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.xxl),
      children: [
        // Step 1: the tracking reference card.
        CheckoutSectionCard(
          child: Row(
            children: [
              Icon(Icons.receipt_long_outlined, color: palette.primary),
              const SizedBox(width: IgongoSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('TRACKING REFERENCE', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
                    Text('Order #$orderId', style: context.text.titleSmall),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: IgongoSpace.md),
        // Step 2: the status hero: the status as the title, and the minutes on the road.
        CheckoutSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: palette.success.withValues(alpha: 0.2),
                child: Icon(Icons.check, color: palette.success, size: 28),
              ),
              const SizedBox(height: IgongoSpace.md),
              Text(
                track.status,
                textAlign: TextAlign.center,
                style: context.text.headlineSmall?.copyWith(fontFamily: IgongoFonts.brand),
              ),
              const SizedBox(height: IgongoSpace.sm),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      label: 'Usual time on the road',
                      value: track.minutes > 0 ? '${track.minutes} mins' : 'Set by the zone',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: IgongoSpace.md),
        // Step 3: the live steps as a timeline; the current one is marked.
        CheckoutSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Live Preparation Steps', style: context.text.titleSmall),
              const SizedBox(height: IgongoSpace.md),
              _StepRow(title: 'Order Received', index: 0, current: step, last: false),
              _StepRow(title: 'In the Kitchen', index: 1, current: step, last: false),
              _StepRow(title: 'Out for Resort Delivery', index: 2, current: step, last: false),
              _StepRow(title: 'Delivered to Doorstep', index: 3, current: step, last: true),
            ],
          ),
        ),
        const SizedBox(height: IgongoSpace.md),
        // Step 4: the rider, when one is assigned; the code the guest gives at the door.
        CheckoutSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Resort Runner', style: context.text.titleSmall),
              const SizedBox(height: IgongoSpace.sm),
              Text(
                track.riderName ?? 'A rider has not been assigned yet.',
                style: context.text.bodyMedium?.copyWith(color: track.riderName == null ? palette.textMuted : null),
              ),
              if (track.code.isNotEmpty && track.code != 'null') ...[
                const SizedBox(height: IgongoSpace.md),
                Text('Code for the rider', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
                Text(track.code, style: context.text.headlineMedium),
              ],
            ],
          ),
        ),
        const SizedBox(height: IgongoSpace.lg),
        IgongoButton(
          label: 'Return to resort home',
          icon: Icons.home_outlined,
          expand: true,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }

  /// The index of the live step the status points at: 0 received, 1 kitchen, 2 out, 3 delivered.
  static int _stepFor(String status) {
    final s = status.toLowerCase();
    if (s.contains('deliver') && !s.contains('out')) return 3;
    if (s.contains('out') || s.contains('way') || s.contains('rider')) return 2;
    if (s.contains('prepar') || s.contains('kitchen') || s.contains('cook')) return 1;
    return 0;
  }
}

/// One stat in the hero card: a small label over a bold value.
class _Stat extends StatelessWidget {
  /// Creates the stat.
  const _Stat({required this.label, required this.value});

  /// The small label.
  final String label;

  /// The value.
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      children: [
        Text(
          label,
          style: context.text.labelSmall?.copyWith(color: palette.textMuted),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: IgongoSpace.xs),
        Text(value, style: context.text.titleSmall, textAlign: TextAlign.center),
      ],
    );
  }
}

/// One live step: a dot (done, current or to come), its title, and a connecting line.
class _StepRow extends StatelessWidget {
  /// Creates the row.
  const _StepRow({required this.title, required this.index, required this.current, required this.last});

  /// The step's title.
  final String title;

  /// This step's place in the order (0 to 3).
  final int index;

  /// The step the status points at.
  final int current;

  /// True for the last step, which has no line below it.
  final bool last;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final done = index < current;
    final now = index == current;
    final color = done || now ? palette.success : palette.textMuted;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Icon(
                  done ? Icons.check_circle : (now ? Icons.radio_button_checked : Icons.circle_outlined),
                  size: 20,
                  color: color,
                ),
                if (!last) Expanded(child: Container(width: 2, color: done ? palette.success : palette.border)),
              ],
            ),
          ),
          const SizedBox(width: IgongoSpace.sm),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: IgongoSpace.md),
              child: Text(
                title,
                style: context.text.bodyMedium?.copyWith(
                  color: now ? palette.primary : color,
                  fontWeight: now ? FontWeight.w600 : null,
                ),
              ),
            ),
          ),
        ],
      ),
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
