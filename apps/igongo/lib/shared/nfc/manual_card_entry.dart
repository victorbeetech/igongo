// The manual fallback for a scan: type the card number (such as `C-00001`)
// when the chip cannot be read. Returns the typed number, or null on cancel.
// The dialog owns its text controller, so the controller is disposed only
// after the dialog has left the tree.

import 'package:material_ui/material_ui.dart';

import '../ui/button/igongo_button.dart';
import '../ui/field/igongo_field.dart';

/// Asks for a card number. Null when the person cancels or types nothing.
Future<String?> askCardNumber(BuildContext context) async {
  // Step 1: the dialog shows and returns what was typed (or null on cancel).
  final typed = await showDialog<String>(context: context, builder: (_) => const _CardNumberDialog());
  // Step 2: an empty or blank entry counts as cancelled.
  final value = typed?.trim() ?? '';
  return value.isEmpty ? null : value;
}

/// The dialog body. It creates and disposes its own controller with its state.
class _CardNumberDialog extends StatefulWidget {
  /// Creates the dialog.
  const _CardNumberDialog();

  @override
  State<_CardNumberDialog> createState() => _CardNumberDialogState();
}

class _CardNumberDialogState extends State<_CardNumberDialog> {
  /// The typed card number.
  final _controller = TextEditingController();

  @override
  void dispose() {
    // Step 1: released here, once, when the dialog leaves the tree.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Type the card number'),
    content: IgongoField(
      label: 'Card number',
      hint: 'C-00001',
      controller: _controller,
      onSubmitted: (v) => Navigator.of(context).pop(v),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      IgongoButton(label: 'Use this card', onPressed: () => Navigator.of(context).pop(_controller.text)),
    ],
  );
}
