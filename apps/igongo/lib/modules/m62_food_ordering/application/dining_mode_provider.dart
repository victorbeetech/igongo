// The Food tab's dining choice: Dine-in, Deli very (delivery) or Takeaway.
// It is the guest's own pick on this screen and is kept while the app runs.
// It holds an order type word from the server's list, so it never needs sample data.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifier that holds the chosen order type; it starts on dine-in, as in the design.
class DiningMode extends Notifier<String> {
  /// The starting choice when the app opens.
  @override
  String build() => 'dine_in';

  /// Makes [type] the chosen order type, such as 'delivery' or 'takeaway'.
  void set(String type) => state = type;
}

/// Provider for the Food tab's dining choice.
final diningModeProvider = NotifierProvider<DiningMode, String>(DiningMode.new);
