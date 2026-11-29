// The live order tracker: the order's real stages from the server (received,
// in the kitchen, ready or out for delivery, served or delivered), the rider and
// the code for the door when it is a delivery, the items and what was paid.
// It refreshes every 15 seconds while it is open. Guests can cancel while the
// server allows it and rate the order once it is delivered.

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/button/igongo_button.dart';
import '../../../../../shared/ui/toast/igongo_toast.dart';
import '../../../application/orders_providers.dart';
import '../../../domain/delivery_track.dart';
import '../../../domain/order.dart';
import '../../../domain/order_stages.dart';
import '../../../domain/order_type.dart';
import '../../rate_order_sheet.dart';
import '../checkout_app_bar.dart';
import '../checkout_section_card.dart';
import 'tracking_step_tile.dart';

/// How often the tracker asks the server for the order again.
const Duration kTrackerRefreshEvery = Duration(seconds: 15);

/// The tracker for one order, by its [orderId].
class OrderTrackingScreen extends ConsumerStatefulWidget {
  /// Creates the tracker for [orderId].
  const OrderTrackingScreen({super.key, required this.orderId});

  /// The order's ID.
  final String orderId;

  @override
  ConsumerState<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends ConsumerState<OrderTrackingScreen> {
  /// Asks the server for the order again on every tick.
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(kTrackerRefreshEvery, (_) {
      ref.invalidate(myOrdersProvider);
      ref.invalidate(trackProvider(widget.orderId));
    });
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(myOrdersProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: const CheckoutAppBar(title: 'Order Tracking'),
      body: orders.when(
        // Loading: a spinner until the first list arrives.
        loading: () => const Center(child: CircularProgressIndicator()),
        // Error: say so, with a way to try again.
        error: (_, _) => _Notice(
          message: 'Could not load your order. Check your connection and try again.',
          onRetry: () => ref.invalidate(myOrdersProvider),
        ),
        data: (list) {
          // Find this order in the guest's list; a missing one is said plainly.
          final order = list.where((o) => o.id == widget.orderId).firstOrNull;
          if (order == null) return const _Notice(message: 'This order is not in your list.');
          return _TrackerBody(order: order);
        },
      ),
    );
  }
}

/// The tracker once the order is loaded.
class _TrackerBody extends ConsumerWidget {
  /// Creates the body for [order].
  const _TrackerBody({required this.order});

  /// The order to show.
  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final progress = progressOf(order.status);
    // The rider and the code for the door, for deliveries only.
    final track = order.type == 'delivery' ? ref.watch(trackProvider(order.id)).valueOrNull : null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, IgongoSpace.xxl),
      children: [
        // Step 1: the ticket number, the type and the status.
        Row(
          children: [
            Expanded(child: Text('Order ${order.number}', style: context.text.labelMedium)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.sm, vertical: IgongoSpace.xxs),
              decoration: BoxDecoration(
                color: progress == OrderProgress.delivered ? palette.success : palette.primaryContainer,
                borderRadius: BorderRadius.circular(IgongoRadius.pill),
              ),
              child: Text(
                _statusWords(progress),
                style: context.text.labelSmall?.copyWith(
                  color: progress == OrderProgress.delivered ? palette.onPrimary : palette.primaryText,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: IgongoSpace.xs),
        Text(orderTypeWords(order.type), style: context.text.bodyMedium?.copyWith(color: palette.textMuted)),
        const SizedBox(height: IgongoSpace.md),
        // Step 2: the stages, from the server's status.
        if (progress == OrderProgress.cancelled)
          const _Notice(message: 'This order was cancelled.')
        else
          CheckoutSectionCard(child: _Stages(order: order, progress: progress)),
        // Step 3: the rider and the code for the door, once a delivery is on its way.
        if (track != null) ...[
          const SizedBox(height: IgongoSpace.md),
          _RiderCard(track: track),
        ],
        const SizedBox(height: IgongoSpace.md),
        // Step 4: what was ordered, and what was paid.
        CheckoutSectionCard(child: _Items(order: order)),
        const SizedBox(height: IgongoSpace.lg),
        // Step 5: cancel while the server allows it, and rate once delivered.
        if (order.cancellable)
          IgongoButton(
            label: 'Cancel order',
            variant: ButtonVariant.secondary,
            expand: true,
            onPressed: () => _cancel(context, ref),
          ),
        if (order.canRate) ...[
          const SizedBox(height: IgongoSpace.sm),
          IgongoButton(label: 'Rate this order', expand: true, onPressed: () => showRateOrderSheet(context, order)),
        ],
        const SizedBox(height: IgongoSpace.sm),
        IgongoButton(
          label: 'Back to food',
          variant: ButtonVariant.secondary,
          expand: true,
          onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    );
  }

  /// Asks first, then cancels the order on the server.
  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel this order?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Keep it')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Cancel order')),
        ],
      ),
    );
    if (sure != true) return;
    try {
      await ref.read(ordersApiProvider).cancel(order.id);
      ref.invalidate(myOrdersProvider);
      if (context.mounted) showIgongoToast(context, 'Order ${order.number} cancelled');
    } on Exception catch (e) {
      if (context.mounted) showIgongoToast(context, '$e');
    }
  }

  /// Words for the status badge.
  static String _statusWords(OrderProgress p) => switch (p) {
    OrderProgress.awaitingPayment => 'AWAITING PAYMENT',
    OrderProgress.received => 'RECEIVED',
    OrderProgress.preparing => 'PREPARING',
    OrderProgress.ready => 'ON THE WAY',
    OrderProgress.delivered => 'DELIVERED',
    OrderProgress.cancelled => 'CANCELLED',
  };
}

/// The four stages for the order's type, each done, current or still to come.
class _Stages extends StatelessWidget {
  /// Creates the stage list for [order] at [progress].
  const _Stages({required this.order, required this.progress});

  /// The order (its type gives the stage words).
  final Order order;

  /// Where it is now.
  final OrderProgress progress;

  @override
  Widget build(BuildContext context) {
    final words = stageWordsOf(order.type);
    final titles = ['Order received', 'In the kitchen', words.ready, words.done];
    // How many stages are done: 0 while awaiting payment, up to 4 once delivered.
    final doneCount = switch (progress) {
      OrderProgress.awaitingPayment || OrderProgress.cancelled => 0,
      OrderProgress.received => 1,
      OrderProgress.preparing => 2,
      // Ready and on the way: the first two stages are done, the third is current.
      OrderProgress.ready => 2,
      OrderProgress.delivered => 4,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order progression', style: context.text.titleMedium),
        const SizedBox(height: IgongoSpace.md),
        for (var k = 0; k < titles.length; k++)
          TrackingStepTile(
            title: titles[k],
            detail: k == 0 && progress == OrderProgress.awaitingPayment ? 'Waiting for your payment' : '',
            state: k < doneCount
                ? TrackStageState.done
                : (k == doneCount ? TrackStageState.active : TrackStageState.upcoming),
            isLast: k == titles.length - 1,
          ),
        const SizedBox(height: IgongoSpace.xs),
        Text('Ready by ${_clock(order.readyAt)}', style: context.text.bodySmall),
      ],
    );
  }

  /// A clock time (HH:MM) from the server's ISO time, or a dash when it is not a time.
  static String _clock(String iso) {
    final t = DateTime.tryParse(iso)?.toLocal();
    if (t == null) return '—';
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }
}

/// The rider and the code to give at the door.
class _RiderCard extends StatelessWidget {
  /// Creates the card for [track].
  const _RiderCard({required this.track});

  /// The delivery's tracking.
  final DeliveryTrack track;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CheckoutSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Rider', style: context.text.titleMedium),
          const SizedBox(height: IgongoSpace.xs),
          Text(track.riderName ?? 'Rider not assigned yet', style: context.text.bodyLarge),
          if (track.minutes > 0)
            Text('Usual time on the road: ${track.minutes} mins', style: context.text.bodySmall),
          if (track.code.isNotEmpty) ...[
            const SizedBox(height: IgongoSpace.sm),
            Text('Code for the rider', style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
            Text(track.code, style: context.text.headlineSmall),
          ],
        ],
      ),
    );
  }
}

/// The items and the paid amount.
class _Items extends StatelessWidget {
  /// Creates the list for [order].
  const _Items({required this.order});

  /// The order.
  final Order order;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order summary', style: context.text.titleMedium),
        const SizedBox(height: IgongoSpace.sm),
        for (final l in order.lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: IgongoSpace.xxs),
            child: Row(
              children: [
                Expanded(child: Text('${l.quantity} × ${l.name}', style: context.text.bodyMedium)),
                Text(ugx(l.lineTotal), style: context.text.bodyMedium),
              ],
            ),
          ),
        const Divider(height: IgongoSpace.lg),
        Row(
          children: [
            Expanded(child: Text(order.paid > 0 ? 'Paid' : 'Due', style: context.text.bodyMedium)),
            Text(
              ugx(order.paid > 0 ? order.paid : order.owed),
              style: context.text.titleMedium?.copyWith(color: palette.primary),
            ),
          ],
        ),
        Text('Includes VAT (18%)', style: context.text.bodySmall?.copyWith(color: palette.textMuted)),
      ],
    );
  }
}

/// A short message with an optional retry (for errors and empty states).
class _Notice extends StatelessWidget {
  /// Creates the notice.
  const _Notice({required this.message, this.onRetry});

  /// What to say.
  final String message;

  /// Tries again, when given.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(IgongoSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center, style: context.text.bodyMedium),
          if (onRetry != null) ...[
            const SizedBox(height: IgongoSpace.md),
            IgongoButton(label: 'Try again', onPressed: onRetry),
          ],
        ],
      ),
    ),
  );
}
