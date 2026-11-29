// S01-16 Services, live: the super admin adds, edits and takes off what the hotel
// offers in every booking module (spa, pool, museum, shop, venues, tables, rooms, events).
// Each change is saved to that module's API, which checks the permission and records it
// in the audit trail.

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../application/services_providers.dart';
import '../../data/services_api.dart';
import 'service_edit_dialog.dart';

/// The Services screen: every service, grouped by module, with its switch and edit button.
class ServicesScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const ServicesScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveView<List<ServiceRow>>(
    screenName: screen.spec.name,
    value: ref.watch(servicesProvider),
    onRetry: () => ref.invalidate(servicesProvider),
    sample: (_) => screenLayout(screen),
    builder: (context, rows, _) => _ServicesBody(rows: rows),
  );
}

/// The services list and its add button.
class _ServicesBody extends ConsumerWidget {
  /// Creates the list for [rows].
  const _ServicesBody({required this.rows});

  /// Every service with its module.
  final List<ServiceRow> rows;

  /// Saves [offering] into [module], then reloads the list.
  Future<void> _save(BuildContext context, WidgetRef ref, ServiceModule module, Json offering) async {
    try {
      await ref.read(servicesApiProvider).save(module, offering);
      ref.invalidate(servicesProvider);
    } on Object {
      // Nothing was saved on the server; say so.
      if (context.mounted) showIgongoToast(context, 'Could not save the service. Try again.');
    }
  }

  /// Opens the edit dialog and saves the result to [module].
  Future<void> _edit(BuildContext context, WidgetRef ref, ServiceModule module, Json offering) async {
    final edited = await showDialog<Json>(context: context, builder: (_) => ServiceEditDialog(offering: offering));
    if (edited != null && context.mounted) await _save(context, ref, module, edited);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScreenListView(
      children: [
        // Step 1: one section per module, each with its services.
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No services yet. Add the first one in a module below.'),
          ),
        for (final module in serviceModules) ...[
          SectionHeader(module.label),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: IgongoCard(
              child: Column(
                children: [
                  // Step 2: one row per service of this module, with its switch and edit button.
                  for (final row in rows.where((r) => r.module.path == module.path))
                    ListTile(
                      title: Text('${row.offering['name']}'),
                      subtitle: Text('UGX ${row.offering['price']} · capacity ${row.offering['capacity']}'),
                      trailing: Wrap(
                        children: [
                          Switch(
                            value: row.offering['active'] as bool? ?? false,
                            onChanged: (v) => _save(context, ref, module, {...row.offering, 'active': v}),
                          ),
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => _edit(context, ref, module, row.offering),
                          ),
                        ],
                      ),
                    ),
                  // Step 3: add a service to this module.
                  ListTile(
                    leading: const Icon(Icons.add),
                    title: Text('Add to ${module.label}'),
                    onTap: () => _edit(context, ref, module, const {'active': true, 'kind': 'slot', 'capacity': 1}),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: IgongoButton(label: 'Refresh', variant: ButtonVariant.secondary, expand: true, onPressed: () => ref.invalidate(servicesProvider)),
        ),
      ],
    );
  }
}
