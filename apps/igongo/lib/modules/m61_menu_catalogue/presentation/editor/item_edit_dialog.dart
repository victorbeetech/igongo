// The dialog to add or edit one menu item. Prices are typed here by the super admin
// and saved to the menu API; nothing in the app sets a price.

import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_client.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/field/igongo_field.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../../../m62_food_ordering/domain/outlet.dart';

/// Edits one menu item. [item] is the item to edit, or a new one with an empty name.
class ItemEditDialog extends StatefulWidget {
  /// Creates the dialog for [item]; [outlets] are the choices, and [outletKey] is the default for a new item.
  const ItemEditDialog({super.key, required this.item, required this.outletKey, required this.outlets});

  /// Every outlet the item can belong to (the super admin picks one).
  final List<Outlet> outlets;

  /// The item as JSON (its id is kept on save).
  final Json item;

  /// The outlet a new item is added to.
  final String outletKey;

  @override
  State<ItemEditDialog> createState() => _ItemEditDialogState();
}

class _ItemEditDialogState extends State<ItemEditDialog> {
  // Text fields, filled from the item when the dialog opens.
  late final _name = TextEditingController(text: widget.item['name'] as String? ?? '');
  late final _section = TextEditingController(text: widget.item['section'] as String? ?? '');
  late final _price = TextEditingController(text: widget.item['price'] == null ? '' : '${widget.item['price']}');
  late final _prep = TextEditingController(text: widget.item['prepMinutes'] == null ? '' : '${widget.item['prepMinutes']}');
  late bool _active = widget.item['active'] as bool? ?? true;
  // The outlet the item belongs to: its own, or the default for a new item.
  late String _outlet = widget.item['outlet'] as String? ?? widget.outletKey;

  @override
  void dispose() {
    // Step 1: free the four controllers when the dialog closes.
    _name.dispose();
    _section.dispose();
    _price.dispose();
    _prep.dispose();
    super.dispose();
  }

  /// Returns the item with the typed fields; a price or prep time that is not a number stops the save.
  void _save() {
    // Step 1: the price and prep time must be whole numbers.
    final price = int.tryParse(_price.text.trim());
    final prep = int.tryParse(_prep.text.trim());
    if (price == null || prep == null || _name.text.trim().length < 2 || _section.text.trim().isEmpty) {
      showIgongoToast(context, 'Check the name, section, price and prep time.');
      return;
    }
    // Step 2: keep the id and the other fields; replace the ones on this form.
    Navigator.of(context).pop<Json>({
      ...widget.item,
      'outlet': _outlet,
      'name': _name.text.trim(),
      'section': _section.text.trim(),
      'price': price,
      'prepMinutes': prep,
      'active': _active,
      'visibleToClients': widget.item['visibleToClients'] ?? true,
      'options': widget.item['options'] ?? const <dynamic>[],
      'tags': widget.item['tags'] ?? const <dynamic>[],
      'allergens': widget.item['allergens'] ?? const <dynamic>[],
    });
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.item['id'] == null ? 'New meal' : 'Edit meal'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Step 3: the outlet this item is sold in.
          DropdownButtonFormField<String>(
            initialValue: widget.outlets.any((o) => o.key == _outlet) ? _outlet : null,
            decoration: const InputDecoration(labelText: 'Restaurant'),
            items: [for (final o in widget.outlets) DropdownMenuItem(value: o.key, child: Text(o.name))],
            onChanged: (v) => setState(() => _outlet = v ?? _outlet),
          ),
          IgongoField(label: 'Name', controller: _name),
          IgongoField(label: 'Section (e.g. Mains)', controller: _section),
          IgongoField(label: 'Price (UGX)', controller: _price, keyboardType: TextInputType.number),
          IgongoField(label: 'Prep time (minutes)', controller: _prep, keyboardType: TextInputType.number),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('On the menu'),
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
