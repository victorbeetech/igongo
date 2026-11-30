// The scan modes: what every card tap does while a mode is on. The person
// picks one, taps "Scan", and each tap performs that mode's action until they
// stop. Adding a mode means adding a value here and one case in scan_actions.dart.

import 'package:material_ui/material_ui.dart';

/// One scan mode, with the words and icon the screen shows for it.
enum ScanMode {
  /// Each tap marks the holder as having eaten the meal being served now.
  meals('Meals', 'Each tap marks the staff member as eaten.', Icons.restaurant_outlined),

  /// Each tap clocks the holder in or out at this phone's station.
  attendance('Attendance', 'Each tap clocks the staff member in or out.', Icons.schedule_outlined),

  /// Each tap shows the holder's pay: net pay and payslip count (read only).
  salary('Salary', 'Each tap shows the staff member\'s pay so far.', Icons.payments_outlined),

  /// Each tap shows who holds the card, and offers to assign a blank one.
  lookUp('Who holds this card', 'Each tap shows the holder, or assigns a blank card.', Icons.badge_outlined),

  /// Batch enrolling: the reader stays on, and each blank card gets a person from its Assign button.
  enrol('Enrol cards', 'Tap a blank card, pick the person, then tap the next card.', Icons.how_to_reg_outlined);

  /// Creates a mode.
  const ScanMode(this.label, this.help, this.icon);

  /// The name on the banner and the home row.
  final String label;

  /// One line saying what each tap does.
  final String help;

  /// The icon on the home row.
  final IconData icon;
}
