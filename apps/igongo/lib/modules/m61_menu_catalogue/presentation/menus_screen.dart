// S61-01 Menus, live: every outlet that takes app orders, with how many of its
// dishes are on today's menu and how many are out. The outlets and menus come
// from the menu API (`/api/menu`). Signed out or in preview, the prototype shows.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/catalog/catalog.dart';
import '../../../shared/live/live_view.dart';
import '../../../shared/screens/parts/screen_list_view.dart';
import '../../../shared/screens/screen_layout.dart';
import '../../../shared/ui/card/igongo_card.dart';
import '../../../shared/ui/section/section_header.dart';
import '../../m62_food_ordering/application/orders_providers.dart';
import '../../m62_food_ordering/domain/outlet.dart';
import 'outlets/outlet_access_card.dart';
import 'outlet_menu_row.dart';
import '../application/menu_settings_providers.dart';

/// The Menus screen: one row per outlet inside a card.
class MenusScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const MenusScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveView<List<Outlet>>(
    screenName: screen.spec.name,
    value: ref.watch(outletsProvider),
    onRetry: () => ref.invalidate(outletsProvider),
    sample: (_) => screenLayout(screen),
    builder: (context, outlets, _) => ScreenListView(
      children: [
        // Step 0: the switches that decide which outlets take app orders (the guest Food tab).
        const SectionHeader('Takes app orders'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
          child: ref.watch(menuSettingsProvider).when(
            data: (settings) => OutletAccessCard(settings: settings),
            loading: () => const Padding(padding: EdgeInsets.all(IgongoSpace.lg), child: Center(child: CircularProgressIndicator())),
            error: (_, _) => const Text('Could not load the restaurants. Pull to refresh.'),
          ),
        ),
        const SectionHeader('Restaurants'),
        // Step 1: no outlet yet, so say so plainly.
        if (outlets.isEmpty)
          const Padding(
            padding: EdgeInsets.all(IgongoSpace.lg),
            child: Text('No restaurant takes app orders yet.'),
          )
        else
          // Step 2: one row per outlet, each reading its own menu.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
            child: IgongoCard(
              child: Column(children: [for (final o in outlets) OutletMenuRow(o)]),
            ),
          ),
      ],
    ),
  );
}
