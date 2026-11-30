// Holds the guest's checkout choices for the checkout steps, so every step reads
// and writes the same form. Opening a checkout resets the form and the quote.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/checkout_form.dart';
import '../domain/order_quote.dart';

/// Holds the checkout form. [edit] applies a change and keeps the rest.
class CheckoutFormNotifier extends Notifier<CheckoutForm> {
  @override
  CheckoutForm build() => const CheckoutForm();

  /// Starts a new, empty checkout.
  void reset() => state = const CheckoutForm();

  /// Applies [change] to the current form, for example `(f) => f.copyWith(notes: 'no salt')`.
  void edit(CheckoutForm Function(CheckoutForm form) change) => state = change(state);
}

/// The checkout form shared by the checkout steps.
final checkoutFormProvider = NotifierProvider<CheckoutFormNotifier, CheckoutForm>(CheckoutFormNotifier.new);

/// Holds the server's quote for the checkout under way (discount, fees and total), or null until it is asked for.
class CheckoutQuoteNotifier extends Notifier<OrderQuote?> {
  @override
  OrderQuote? build() => null;

  /// Stores [quote] from the server.
  void set(OrderQuote quote) => state = quote;

  /// Forgets the quote, for example when the order changes.
  void clear() => state = null;
}

/// The server's quote for the checkout under way.
final checkoutQuoteProvider = NotifierProvider<CheckoutQuoteNotifier, OrderQuote?>(CheckoutQuoteNotifier.new);
