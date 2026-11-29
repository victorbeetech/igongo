// One dish on an order the guest is placing now: the dish, how many, its picks
// and the guest's note for the kitchen. There is no saved cart: the dish page
// builds this line and hands it straight to checkout. The API prices the order
// again; [unitPrice] is only what the screen shows.

/// One dish on the order being placed.
class DishLine {
  /// Creates a line. [notes] is the guest's note for the kitchen on this dish, or null.
  const DishLine({
    required this.itemId,
    required this.name,
    required this.quantity,
    required this.options,
    required this.unitPrice,
    this.notes,
  });

  /// The menu item's ID.
  final String itemId;

  /// Its name.
  final String name;

  /// How many dishes.
  final int quantity;

  /// Picks, as `group:choice` keys.
  final List<String> options;

  /// Shillings each, with the picks.
  final int unitPrice;

  /// The guest's note for the kitchen on this dish, or null.
  final String? notes;

  /// What this line costs: its unit price times how many (for display only).
  int get lineTotal => unitPrice * quantity;

  /// The line as the API takes it: the ID, count, picks, and the note only when there is one.
  Map<String, Object> toJson() => {
    'itemId': itemId,
    'quantity': quantity,
    'options': options,
    'notes': ?notes,
  };
}
