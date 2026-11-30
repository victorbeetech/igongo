// Opens the checkout for dishes at an outlet. The checkout is a full page of
// steps (order type and time, delivery place, payment, review). Every step
// shares one draft (the dishes) and one form (the guest's choices).

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/checkout_draft_provider.dart';
import '../../application/checkout_form_provider.dart';
import '../../domain/dish_line.dart';
import 'order_type/order_type_screen.dart';

/// The name of the checkout's first route, so the place step can close back to it.
const String kCheckoutRouteName = 'checkout';

/// Opens the checkout for [lines] at [outlet] with an empty form. Resolves to true when the order was placed.
Future<bool?> openCheckout(BuildContext context, {required String outlet, required List<DishLine> lines}) {
  // Step 1: store the dishes as the draft, and start with an empty form and no quote.
  final container = ProviderScope.containerOf(context);
  container.read(checkoutDraftProvider.notifier).set(CheckoutDraft(outlet: outlet, lines: lines));
  container.read(checkoutFormProvider.notifier).reset();
  container.read(checkoutQuoteProvider.notifier).clear();
  // Step 2: open the first step as a full page, named so the last step can close back to it.
  return Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(
      settings: const RouteSettings(name: kCheckoutRouteName),
      builder: (_) => const OrderTypeScreen(),
    ),
  );
}
