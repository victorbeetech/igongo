// The live order tracker, laid out as the design: a tracking-reference card,
// a status hero with the minutes, the live steps as a timeline, the rider card
// with the code to give at the door. Everything comes from the tracking API for
// one order; the parts the API does not send are left out, not invented.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../modules/m78_receipts_invoicing/receipts_public.dart';
import '../../../../../shared/contact/contact_launchers.dart';
import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../../../shared/ui/toast/igongo_toast.dart';
import '../../../application/orders_providers.dart';
import '../../../domain/delivery_track.dart';
import '../../../domain/track_order.dart';
import 'track_map.dart';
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
              // Step 5: a call button only when the rider's profile has a number.
              if (track.riderPhone != null) ...[
                const SizedBox(height: IgongoSpace.md),
                IgongoButton(
                  label: 'Call rider',
                  icon: Icons.call_outlined,
                  expand: true,
                  onPressed: () => callNumber(context, track.riderPhone!),
                ),
              ],
            ],
          ),
        ),
        // Step 4b: the transit map, when there is a rider position or a delivery point to show.
        if (track.rider != null || track.destination != null) ...[
          const SizedBox(height: IgongoSpace.md),
          CheckoutSectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('On the Way', style: context.text.titleSmall),
                const SizedBox(height: IgongoSpace.md),
                TrackMap(rider: track.rider, destination: track.destination),
              ],
            ),
          ),
        ],
        // Step 5: the order's lines and money, when the delivery is a food order.
        if (track.order case final order?) ...[
          const SizedBox(height: IgongoSpace.md),
          _OrderCard(order: order),
        ],
        // Step 6: where the rider takes it, when the order says so.
        if (track.order case final order? when order.room != null || order.notes != null) ...[
          const SizedBox(height: IgongoSpace.md),
          _DestinationCard(order: order),
        ],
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

/// The payment method's words for the tracker's "paid with" pill, by its key.
String _paidWithLabel(String key) => switch (key) {
  'mtn_momo' => 'MTN MoMo',
  'airtel_money' => 'Airtel Money',
  'card' => 'Card',
  'bank_transfer' => 'Bank transfer',
  'cash' => 'Cash',
  'room_charge' => 'Room charge',
  'corporate_account' => 'Corporate account',
  _ => key,
};

/// The order's lines as ordered, the paid-with pill and the total.
class _OrderCard extends StatelessWidget {
  /// Creates the card for [order].
  const _OrderCard({required this.order});

  /// The food order to show.
  final TrackOrder order;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your Order', style: context.text.titleSmall),
          const SizedBox(height: IgongoSpace.md),
          // Step 1: one row per line, the quantity and name, its options under it, and its total on the right.
          for (final line in order.lines) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text('${line.quantity} × ${line.name}', style: context.text.bodyMedium),
                ),
                const SizedBox(width: IgongoSpace.sm),
                Text(ugx(line.lineTotal), style: context.text.bodyMedium),
              ],
            ),
            if (line.options.isNotEmpty)
              Text(
                line.options.join(', '),
                style: context.text.bodySmall?.copyWith(color: palette.textMuted),
              ),
            const SizedBox(height: IgongoSpace.sm),
          ],
          const Divider(height: IgongoSpace.lg),
          // Step 2: who paid, as a pill, when a payment has come in.
          if (order.paidBy != null)
            Align(
              alignment: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(IgongoRadius.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: 2),
                  child: Text(
                    'Paid with ${_paidWithLabel(order.paidBy!)}',
                    style: context.text.labelSmall?.copyWith(color: palette.success, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          const SizedBox(height: IgongoSpace.sm),
          // Step 3: the total, with VAT included in the price.
          Row(
            children: [
              Expanded(child: Text('Total', style: context.text.titleSmall)),
              Text(ugx(order.total), style: context.text.titleSmall),
            ],
          ),
          // Step 4: the e-receipt, once something is paid.
          if (order.receiptId != null) ...[
            const SizedBox(height: IgongoSpace.md),
            _ReceiptButton(paymentId: order.receiptId!),
          ],
        ],
      ),
    );
  }
}

/// Opens the e-receipt of the payment [paymentId] in the receipt ticket.
/// Finds it in the guest's own receipts; says so when it is not there.
class _ReceiptButton extends ConsumerWidget {
  /// Creates the button for [paymentId].
  const _ReceiptButton({required this.paymentId});

  /// The payment whose receipt opens.
  final String paymentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IgongoButton(
      label: 'View e-receipt',
      icon: Icons.receipt_long_outlined,
      expand: true,
      onPressed: () async {
        // Step 1: read the guest's receipts and find this payment's.
        final receipts = await ref.read(myReceiptsProvider.future);
        final match = receipts.where((r) => r.id == paymentId).firstOrNull;
        if (!context.mounted) return;
        // Step 2: open its ticket, or say it is not there yet.
        if (match == null) {
          showIgongoToast(context, 'This receipt is not ready yet.');
          return;
        }
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReceiptDetailScreen(receipt: match)));
      },
    );
  }
}

/// The room and the guest's notes, for the rider.
class _DestinationCard extends StatelessWidget {
  /// Creates the card for [order].
  const _DestinationCard({required this.order});

  /// The food order to show.
  final TrackOrder order;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Delivering To', style: context.text.titleSmall),
          // Step 1: the room, when the order has one.
          if (order.room != null) ...[
            const SizedBox(height: IgongoSpace.sm),
            Text('Room ${order.room}', style: context.text.bodyMedium),
          ],
          // Step 2: the guest's instructions for the rider, when given.
          if (order.notes != null) ...[
            const SizedBox(height: IgongoSpace.sm),
            Text('Instructions', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
            Text(order.notes!, style: context.text.bodyMedium),
          ],
        ],
      ),
    );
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
