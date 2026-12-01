// Holds the order being checked out (its outlet and dish lines), so every
// checkout screen reads the same live order instead of receiving it through
// constructors. The dish page writes it when the guest taps Order now.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dish_line.dart';

/// The order under checkout: the outlet it is for and the lines in it.
class CheckoutDraft {
  /// Creates a draft for [outlet] with [lines].
  const CheckoutDraft({required this.outlet, required this.lines});

  /// The outlet the order is placed at.
  final String outlet;

  /// The dish lines in the order.
  final List<DishLine> lines;

  /// The order total before any delivery fee: each line's unit price times its quantity.
  int get subtotal => lines.fold(0, (sum, line) => sum + line.unitPrice * line.quantity);
}

/// Holds the current checkout draft, or null when no order is being checked out.
class CheckoutDraftNotifier extends Notifier<CheckoutDraft?> {
  @override
  CheckoutDraft? build() => null;

  /// Stores [draft] as the order under checkout.
  void set(CheckoutDraft draft) => state = draft;

  /// Clears the draft once the order is placed or abandoned.
  void clear() => state = null;
}

/// The checkout draft shared by the checkout screens.
final checkoutDraftProvider = NotifierProvider<CheckoutDraftNotifier, CheckoutDraft?>(CheckoutDraftNotifier.new);
