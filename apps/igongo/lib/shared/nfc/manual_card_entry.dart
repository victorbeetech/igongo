// The manual fallback for a scan: type the card number (such as `C-00001`)
// when the chip cannot be read. Returns the typed number, or null on cancel.

import 'package:material_ui/material_ui.dart';

import '../ui/button/igongo_button.dart';
import '../ui/field/igongo_field.dart';

/// Asks for a card number. Null when the person cancels or types nothing.
Future<String?> askCardNumber(BuildContext context) async {
  final controller = TextEditingController();
  final typed = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Type the card number'),
      content: IgongoField(label: 'Card number', hint: 'C-00001', controller: controller, onSubmitted: (v) => Navigator.of(ctx).pop(v)),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
        IgongoButton(label: 'Use this card', onPressed: () => Navigator.of(ctx).pop(controller.text)),
      ],
    ),
  );
  controller.dispose();
  final value = typed?.trim() ?? '';
  return value.isEmpty ? null : value;
}
