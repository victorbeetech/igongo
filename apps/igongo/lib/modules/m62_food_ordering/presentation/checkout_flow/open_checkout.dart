// Opens the checkout flow from anywhere a dish is ordered (Order now, the cart,
// the venue bar, order again). It starts a fresh draft with a new checkout
// key and shows the first step, the location.

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/checkout_draft_controller.dart';
import 'checkout_location_screen.dart';

/// Starts a new checkout and opens its first step.
void openCheckout(BuildContext context, WidgetRef ref) {
  // Step 1: a fresh draft (new key) for this checkout.
  ref.read(checkoutDraftProvider.notifier).start();
  // Step 2: open the location step.
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CheckoutLocationScreen()));
}
