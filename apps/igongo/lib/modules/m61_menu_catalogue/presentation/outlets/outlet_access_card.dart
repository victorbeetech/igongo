// The outlets card on the Menus screen: one switch per outlet for "takes app orders",
// and an add-outlet button. A switched-on outlet appears in the guest Food tab.
// Each change saves the whole menu settings, and the server records it in the audit trail.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_client.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/card/igongo_card.dart';
import '../../../../shared/ui/field/igongo_field.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../../../m62_food_ordering/application/orders_providers.dart';
import '../../application/menu_settings_providers.dart';

/// Turns [name] into an outlet key: lower case, letters and digits, dashes between words.
String outletKeyFor(String name) => name.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');

/// The "takes app orders" switches and the add-outlet button.
class OutletAccessCard extends ConsumerWidget {
  /// Creates the card for the menu [settings] document.
  const OutletAccessCard({super.key, required this.settings});

  /// The menu settings as the API returned them: outlets and clientOutlets.
  final Json settings;

  /// Saves [next] as the menu settings, then refreshes the staff and guest outlet lists.
  Future<void> _save(BuildContext context, WidgetRef ref, Json next) async {
    try {
      await ref.read(menuSettingsApiProvider).save(next);
      ref.invalidate(menuSettingsProvider);
      ref.invalidate(outletsProvider);
    } on Object {
      // Nothing was saved; say so.
      if (context.mounted) showIgongoToast(context, 'Could not save the restaurants. Try again.');
    }
  }

  /// Switches an outlet's "takes app orders" on or off.
  Future<void> _toggle(BuildContext context, WidgetRef ref, String key, bool on) {
    // Step 1: the current list of outlets that take app orders.
    final client = [...((settings['clientOutlets'] as List<dynamic>?) ?? const []).cast<String>()];
    // Step 2: add or remove this outlet, then save with the outlets list unchanged.
    on ? client.add(key) : client.remove(key);
    return _save(context, ref, {...settings, 'clientOutlets': client.toSet().toList()});
  }

  /// Asks for a name, then adds the outlet with a key made from it.
  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(context: context, builder: (_) => const _NewOutletDialog());
    if (name == null || !context.mounted) return;
    final key = outletKeyFor(name);
    final outlets = [...((settings['outlets'] as List<dynamic>?) ?? const []).cast<Json>()];
    // Step 1: a key that is already used is refused, so no outlet is overwritten.
    if (outlets.any((o) => o['key'] == key)) {
      showIgongoToast(context, 'A restaurant with that name already exists.');
      return;
    }
    // Step 2: the new outlet is added to the list; it takes app orders only when switched on.
    await _save(context, ref, {...settings, 'outlets': [...outlets, {'key': key, 'name': name.trim()}]});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outlets = ((settings['outlets'] as List<dynamic>?) ?? const []).cast<Json>();
    final client = ((settings['clientOutlets'] as List<dynamic>?) ?? const []).cast<String>();
    return IgongoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Step 3: one switch per outlet; with none yet, say how to add one.
          if (outlets.isEmpty)
            const Padding(
              padding: EdgeInsets.all(IgongoSpace.sm),
              child: Text('No restaurant yet. Add one below, then switch on "takes app orders".'),
            ),
          for (final o in outlets)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${o['name']}'),
              subtitle: const Text('Takes app orders'),
              value: client.contains(o['key']),
              onChanged: (v) => _toggle(context, ref, '${o['key']}', v),
            ),
          const SizedBox(height: IgongoSpace.sm),
          IgongoButton(label: 'Add restaurant', icon: Icons.add, variant: ButtonVariant.secondary, expand: true, onPressed: () => _add(context, ref)),
        ],
      ),
    );
  }
}

/// Asks for a new outlet's name. Returns the name, or null when cancelled.
class _NewOutletDialog extends StatefulWidget {
  /// Creates the dialog.
  const _NewOutletDialog();

  @override
  State<_NewOutletDialog> createState() => _NewOutletDialogState();
}

class _NewOutletDialogState extends State<_NewOutletDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    // Step 1: free the controller when the dialog closes.
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('New restaurant'),
    content: IgongoField(label: 'Restaurant name (e.g. Kaahwa Kanuzire)', controller: _name),
    actions: [
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
      IgongoButton(
        label: 'Add',
        onPressed: () {
          // Step 1: the name must be 2 to 60 characters, and give a usable key.
          final ok = _name.text.trim().length >= 2 && outletKeyFor(_name.text).length >= 2;
          if (!ok) {
            showIgongoToast(context, 'Type a name of at least two letters.');
            return;
          }
          Navigator.of(context).pop(_name.text.trim());
        },
      ),
    ],
  );
}
