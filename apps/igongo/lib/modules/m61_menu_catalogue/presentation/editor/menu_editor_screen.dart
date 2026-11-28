// S61-02 Menu editor, live: the super admin adds, edits and takes off items of every
// outlet. Prices and everything else are saved to the menu API; "take off" switches an
// item off (items are never deleted, so past orders keep their names).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_client.dart';
import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/live/live_view.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/screens/screen_layout.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/card/igongo_card.dart';
import '../../../../shared/ui/section/section_header.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../../../m62_food_ordering/application/orders_providers.dart';
import '../../../m62_food_ordering/domain/outlet.dart';
import '../../application/menu_admin_providers.dart';
import '../../application/menu_settings_providers.dart';
import 'item_edit_dialog.dart';

/// The Menu editor screen: every item, grouped by outlet, with its switch and edit button.
class MenuEditorScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const MenuEditorScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveView<List<Json>>(
    screenName: screen.spec.name,
    value: ref.watch(menuAdminItemsProvider),
    onRetry: () => ref.invalidate(menuAdminItemsProvider),
    sample: (_) => screenLayout(screen),
    builder: (context, items, _) => _EditorBody(items: items),
  );
}

/// The item list and the add button.
class _EditorBody extends ConsumerWidget {
  /// Creates the list for [items].
  const _EditorBody({required this.items});

  /// Every menu item, as the API returned it.
  final List<Json> items;

  /// Saves [item] (adds or changes it), then reloads the editor and the guest menu.
  Future<void> _save(BuildContext context, WidgetRef ref, Json item) async {
    try {
      await ref.read(menuAdminApiProvider).save(item, isNew: item['id'] == null);
      ref.invalidate(menuAdminItemsProvider);
      ref.invalidate(outletsProvider);
    } on Object {
      // Nothing was saved on the server; say so.
      if (context.mounted) showIgongoToast(context, 'Could not save the meal. Try again.');
    }
  }

  /// Opens the edit dialog for [item]; a new item defaults to the first outlet.
  Future<void> _edit(BuildContext context, WidgetRef ref, Json item, List<Outlet> outlets) async {
    final fallback = outlets.isEmpty ? '' : outlets.first.key;
    // Step 1: the super admin's lists for the section drop-down and the tick boxes.
    final settings = await ref.read(menuSettingsProvider.future);
    List<String> listOf(String field) => ((settings[field] as List<dynamic>?) ?? const []).cast<String>();
    if (!context.mounted) return;
    // Step 2: open the dialog with those lists.
    final edited = await showDialog<Json>(
      context: context,
      builder: (_) => ItemEditDialog(
        item: item,
        outletKey: item['outlet'] as String? ?? fallback,
        outlets: outlets,
        sections: listOf('sections'),
        tags: listOf('tags'),
        allergens: listOf('allergens'),
      ),
    );
    if (edited != null && context.mounted) await _save(context, ref, edited);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: the outlets, for the add button's default outlet and the group names.
    final outlets = ref.watch(outletsProvider).value ?? const [];
    return ScreenListView(
      children: [
        const SectionHeader('Meals'),
        // Step 2: no item yet: say so plainly.
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(IgongoSpace.lg),
            child: Text('No meals yet. Add the first one below.'),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
            child: IgongoCard(
              child: Column(
                children: [
                  // Step 3: one row per item, with its outlet, price and its controls.
                  for (final item in items)
                    ListTile(
                      title: Text('${item['name']}'),
                      subtitle: Text('${item['section']} · ${item['outlet']} · UGX ${item['price']}'),
                      trailing: Wrap(
                        children: [
                          Switch(
                            value: item['active'] as bool? ?? false,
                            onChanged: (v) => _save(context, ref, {...item, 'active': v}),
                          ),
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _edit(context, ref, item, outlets),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        // Step 4: add an item; the dialog lets the super admin pick its outlet.
        Padding(
          padding: const EdgeInsets.all(IgongoSpace.lg),
          child: IgongoButton(
            label: 'Add meal',
            icon: Icons.add,
            expand: true,
            onPressed: outlets.isEmpty ? null : () => _edit(context, ref, const {}, outlets),
          ),
        ),
      ],
    );
  }
}
