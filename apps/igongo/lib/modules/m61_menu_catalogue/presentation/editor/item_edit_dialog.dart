// The dialog to add or edit one meal. Section, tags and allergens are picked from the
// super admin's lists, never typed. Prices are typed here by the super admin and saved
// to the menu API; nothing in the app sets a price.

import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_client.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/field/igongo_field.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../../../m62_food_ordering/domain/outlet.dart';

/// Edits one meal. [item] is the meal to edit, or a new one with an empty name.
class ItemEditDialog extends StatefulWidget {
  /// Creates the dialog for [item]. [outlets] are the restaurants, [sections] the meal sections,
  /// and [tags] and [allergens] the tick choices. [outletKey] is the default restaurant for a new meal.
  const ItemEditDialog({
    super.key,
    required this.item,
    required this.outletKey,
    required this.outlets,
    required this.sections,
    required this.tags,
    required this.allergens,
  });

  /// Every restaurant the meal can belong to (the super admin picks one).
  final List<Outlet> outlets;

  /// The meal sections to pick from, set by the super admin.
  final List<String> sections;

  /// The tags a meal can carry (tick boxes).
  final List<String> tags;

  /// The allergens a meal can list (tick boxes).
  final List<String> allergens;

  /// The meal as JSON (its id is kept on save).
  final Json item;

  /// The restaurant a new meal is added to.
  final String outletKey;

  @override
  State<ItemEditDialog> createState() => _ItemEditDialogState();
}

class _ItemEditDialogState extends State<ItemEditDialog> {
  // Text fields, filled from the meal when the dialog opens.
  late final _name = TextEditingController(text: widget.item['name'] as String? ?? '');
  late final _price = TextEditingController(text: widget.item['price'] == null ? '' : '${widget.item['price']}');
  late final _prep = TextEditingController(
    text: widget.item['prepMinutes'] == null ? '' : '${widget.item['prepMinutes']}',
  );
  // The optional dish details: blank means the kitchen has not set them.
  late final _calories = TextEditingController(text: _optionalText('calories'));
  late final _serves = TextEditingController(text: _optionalText('serves'));
  late final _compareAt = TextEditingController(text: _optionalText('compareAtPrice'));
  late bool _active = widget.item['active'] as bool? ?? true;
  // The restaurant the meal belongs to: its own, or the default for a new meal.
  late String _outlet = widget.item['outlet'] as String? ?? widget.outletKey;
  // The section: its own, or the first one on the list for a new meal.
  late String? _section =
      (widget.item['section'] as String?) ?? (widget.sections.isEmpty ? null : widget.sections.first);
  // The ticked tags and allergens.
  late final List<String> _tags = _listOf('tags');
  late final List<String> _allergens = _listOf('allergens');

  /// The number stored on the meal under [field] as text, or empty when it is not set.
  String _optionalText(String field) => widget.item[field] == null ? '' : '${widget.item[field]}';

  /// Turns the text in [c] into a whole number, or null when it is blank or not a number.
  int? _optionalInt(TextEditingController c) => int.tryParse(c.text.trim());

  /// The ticked list stored on the meal under [field], as strings.
  List<String> _listOf(String field) => ((widget.item[field] as List<dynamic>?) ?? const []).cast<String>().toList();

  @override
  void dispose() {
    // Step 1: free the three controllers when the dialog closes.
    _name.dispose();
    _price.dispose();
    _prep.dispose();
    _calories.dispose();
    _serves.dispose();
    _compareAt.dispose();
    super.dispose();
  }

  /// Returns the meal with the chosen fields. A missing section, name, price or prep time stops the save.
  void _save() {
    // Step 1: the price and prep time must be whole numbers, and a section must be picked.
    final price = int.tryParse(_price.text.trim());
    final prep = int.tryParse(_prep.text.trim());
    if (price == null || prep == null || _name.text.trim().length < 2 || _section == null) {
      showIgongoToast(context, 'Check the name, section, price and prep time.');
      return;
    }
    // Step 2: keep the id and the other fields; replace the ones on this form.
    Navigator.of(context).pop<Json>({
      ...widget.item,
      'outlet': _outlet,
      'name': _name.text.trim(),
      'section': _section,
      'price': price,
      'prepMinutes': prep,
      'calories': _optionalInt(_calories),
      'serves': _optionalInt(_serves),
      'compareAtPrice': _optionalInt(_compareAt),
      'active': _active,
      'visibleToClients': widget.item['visibleToClients'] ?? true,
      'options': widget.item['options'] ?? const <dynamic>[],
      'tags': _tags,
      'allergens': _allergens,
    });
  }

  /// Ticks or unticks [key] in [list] and rebuilds the dialog.
  void _toggle(List<String> list, String key) => setState(() => list.contains(key) ? list.remove(key) : list.add(key));

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.item['id'] == null ? 'New meal' : 'Edit meal'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Step 3: the restaurant this meal is sold in.
          DropdownButtonFormField<String>(
            initialValue: widget.outlets.any((o) => o.key == _outlet) ? _outlet : null,
            decoration: const InputDecoration(labelText: 'Restaurant'),
            items: [for (final o in widget.outlets) DropdownMenuItem(value: o.key, child: Text(o.name))],
            onChanged: (v) => setState(() => _outlet = v ?? _outlet),
          ),
          // Step 4: the section, from the super admin's list. An empty list means the admin has not added any yet.
          DropdownButtonFormField<String>(
            initialValue: widget.sections.contains(_section) ? _section : null,
            decoration: InputDecoration(
              labelText: 'Section',
              helperText: widget.sections.isEmpty ? 'Add sections in the admin first' : null,
            ),
            items: [for (final s in widget.sections) DropdownMenuItem(value: s, child: Text(s))],
            onChanged: (v) => setState(() => _section = v),
          ),
          IgongoField(label: 'Meal name', controller: _name),
          IgongoField(label: 'Price (UGX)', controller: _price, keyboardType: TextInputType.number),
          IgongoField(label: 'Prep time (minutes)', controller: _prep, keyboardType: TextInputType.number),
          // Step 4b: optional details the guest sees: calories, how many it serves, and the higher 'was' price.
          IgongoField(
            label: 'Calories per portion (optional)',
            controller: _calories,
            keyboardType: TextInputType.number,
          ),
          IgongoField(label: 'Serves (people, optional)', controller: _serves, keyboardType: TextInputType.number),
          IgongoField(label: 'Was price, UGX (optional)', controller: _compareAt, keyboardType: TextInputType.number),
          // Step 5: tags and allergens as tick boxes, from the lists.
          _TickGroup(title: 'Tags', choices: widget.tags, picked: _tags, onToggle: (k) => _toggle(_tags, k)),
          _TickGroup(
            title: 'Allergens',
            choices: widget.allergens,
            picked: _allergens,
            onToggle: (k) => _toggle(_allergens, k),
          ),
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

/// A titled row of tick chips: one per choice, ticked when it is in [picked].
class _TickGroup extends StatelessWidget {
  /// Creates the group.
  const _TickGroup({required this.title, required this.choices, required this.picked, required this.onToggle});

  /// The heading above the chips.
  final String title;

  /// Every choice the super admin set.
  final List<String> choices;

  /// The choices ticked on this meal.
  final List<String> picked;

  /// Called with the choice that was tapped.
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          // No choices yet: say where they are added, instead of an empty row.
          if (choices.isEmpty) const Text('None yet. Add them in the admin under Meal lists.'),
          Wrap(
            spacing: 8,
            children: [
              for (final c in choices)
                FilterChip(label: Text(c), selected: picked.contains(c), onSelected: (_) => onToggle(c)),
            ],
          ),
        ],
      ),
    ),
  );
}
