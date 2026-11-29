// The heat the guest wants on a dish: Not Spicy, Mild or Hot Chili. This is a
// guest preference, not menu data, so it is kept on the order line's note for
// the kitchen. Mild is the default, as in the design.

/// The three heat levels.
enum SpiceLevel {
  /// No heat at all.
  notSpicy('Not Spicy'),

  /// A gentle warmth. The default.
  mild('Mild'),

  /// Full heat.
  hot('Hot Chili');

  /// Creates a level with its on-screen [label].
  const SpiceLevel(this.label);

  /// The words the guest sees, and the words written into the kitchen note.
  final String label;
}

/// Builds the note the kitchen sees: the heat first, then the guest's own words.
String kitchenNote(SpiceLevel spice, String instructions) {
  // Step 1: the heat, always first so the kitchen sees it at a glance.
  final heat = 'Spice: ${spice.label}';
  // Step 2: add the guest's words after it, when there are any.
  final words = instructions.trim();
  return words.isEmpty ? heat : '$heat. $words';
}
