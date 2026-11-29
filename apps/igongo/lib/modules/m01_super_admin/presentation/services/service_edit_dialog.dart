// The dialog to add or edit one service: its name, price, capacity, kind and switch.
// The price is typed by the super admin and saved to the module's API.

import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_client.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/field/igongo_field.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';

/// The ways a service is sold (the bookings kit's kinds).
const serviceKinds = <String, String>{
  'nights': 'Nights (rooms)',
  'slot': 'Time slot',
  'stock': 'Stock (units)',
  'enquiry': 'Enquiry only',
};

/// Edits one service. [offering] is the service to edit, or a new one with no id.
class ServiceEditDialog extends StatefulWidget {
  /// Creates the dialog for [offering].
  const ServiceEditDialog({super.key, required this.offering});

  /// The service as JSON (its id is kept on save).
  final Json offering;

  @override
  State<ServiceEditDialog> createState() => _ServiceEditDialogState();
}

class _ServiceEditDialogState extends State<ServiceEditDialog> {
  // Text fields, filled from the service when the dialog opens.
  late final _name = TextEditingController(text: widget.offering['name'] as String? ?? '');
  late final _price = TextEditingController(text: widget.offering['price'] == null ? '' : '${widget.offering['price']}');
  late final _capacity = TextEditingController(text: widget.offering['capacity'] == null ? '' : '${widget.offering['capacity']}');
  late String _kind = widget.offering['kind'] as String? ?? 'slot';
  late bool _active = widget.offering['active'] as bool? ?? true;

  @override
  void dispose() {
    // Step 1: free the three controllers when the dialog closes.
    _name.dispose();
    _price.dispose();
    _capacity.dispose();
    super.dispose();
  }

  /// Returns the service with the typed fields; a bad number or empty name stops the save.
  void _save() {
    // Step 1: check the name, price and capacity.
    final price = int.tryParse(_price.text.trim());
    final capacity = int.tryParse(_capacity.text.trim());
    if (_name.text.trim().length < 2 || price == null || capacity == null) {
      showIgongoToast(context, 'Check the name, price and capacity.');
      return;
    }
    // Step 2: keep the id and the other fields; replace the ones on this form.
    Navigator.of(context).pop<Json>({
      ...widget.offering,
      'name': _name.text.trim(),
      'price': price,
      'capacity': capacity,
      'kind': _kind,
      'active': _active,
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.offering['id'] == null ? 'New service' : 'Edit service'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IgongoField(label: 'Name', controller: _name),
          IgongoField(label: 'Price (UGX)', controller: _price, keyboardType: TextInputType.number),
          IgongoField(label: 'Capacity', controller: _capacity, keyboardType: TextInputType.number),
          // Step 3: how the service is sold.
          DropdownButtonFormField<String>(
            initialValue: _kind,
            decoration: const InputDecoration(labelText: 'How it is sold'),
            items: [for (final e in serviceKinds.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
            onChanged: (v) => setState(() => _kind = v ?? _kind),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('On sale'),
            value: _active,
            onChanged: (v) => setState(() => _active = v),
          ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      IgongoButton(label: 'Save', onPressed: _save),
    ],
  );
}
