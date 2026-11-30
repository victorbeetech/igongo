// Places the checkout order from the draft and the form, then closes the checkout,
// pays when money is due now, and opens the live tracker. The review step calls
// this with its own request key, so a double tap never orders twice.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/payments/presentation/pay_sheet.dart';
import '../../../../../shared/ui/toast/igongo_toast.dart';
import '../../../../m57_loyalty/points/application/points_providers.dart';
import '../../../application/checkout_body.dart';
import '../../../application/checkout_draft_provider.dart';
import '../../../application/checkout_form_provider.dart';
import '../../../application/last_delivery_provider.dart';
import '../../../application/orders_providers.dart';
import '../open_checkout.dart';
import '../order_tracking/live_tracker_screen.dart';

/// Places the order, then closes the checkout, pays when money is due, and opens the tracker.
/// [context] is the review step's context; the checkout closes back to its first step's route.
Future<void> placeCheckoutOrder(BuildContext context, WidgetRef ref, {required String requestKey}) async {
  // Step 1: the order to place: the dishes and the guest's choices, read once.
  final draft = ref.read(checkoutDraftProvider);
  final form = ref.read(checkoutFormProvider);
  if (draft == null || form.type == null) return;
  // Points: only when the guest switched them on, and never more than the quoted total allows.
  final wallet = ref.read(pointsWalletProvider).valueOrNull;
  final quote = ref.read(checkoutQuoteProvider);
  final points = form.usePoints && wallet != null && quote != null ? wallet.pointsFor(quote.total) : 0;
  final navigator = Navigator.of(context);
  final navigatorContext = navigator.context;
  final container = ProviderScope.containerOf(context);
  try {
    // Step 2: place it; the API prices it again and applies the rules and the code.
    final order = await ref.read(ordersApiProvider).place({
      ...checkoutBody(draft, form),
      'requestKey': requestKey,
      if (points > 0) 'pointsToSpend': points,
    });
    // Step 3: remember the delivery place for next time, and refresh the guest's orders.
    if (form.type == 'delivery') {
      ref.read(lastDeliveryProvider.notifier).set(form.delivery?.zone, form.delivery?.place ?? '');
    }
    container.invalidate(myOrdersProvider);
    container.read(checkoutDraftProvider.notifier).clear();
    // Step 4: close the checkout back to its first step, then close that too, with the placed result.
    navigator.popUntil(ModalRoute.withName(kCheckoutRouteName));
    navigator.pop(true);
    // Step 5: pay now when the order waits for payment, with the method chosen on the payment step.
    if (order.status == 'awaiting_payment' && order.owed > 0) {
      if (!navigatorContext.mounted) return;
      await showPaySheet(
        navigatorContext,
        module: 'food-ordering',
        recordId: order.id,
        label: 'Order ${order.number}',
        owed: order.owed,
        outlet: draft.outlet,
        preselect: form.payment?.method,
      );
      container.invalidate(myOrdersProvider);
    }
    // Step 6: every order opens its live tracker. Open it after the checkout has left the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigator.push(MaterialPageRoute<void>(builder: (_) => LiveTrackerScreen(orderId: order.id)));
    });
    // Step 7: the checkout's choices are used up; start the next checkout empty.
    container.read(checkoutFormProvider.notifier).reset();
  } on Exception catch (e) {
    // Step 8: the order did not go through; say why, if the screen is still there.
    if (navigatorContext.mounted) showIgongoToast(navigatorContext, '$e');
  }
}
