// S62-01..08 The Food tab, live, built from the approved design. Layout, top to
// bottom: the top bar with the venue and a Switch button, the search row with the
// filter button, the Resort Venues row, the section pills, then each section's
// meals (photo, name, description, prep time, price and a View dish button) and
// the out-of-stock dishes. Tapping a meal opens its info page, where it is
// customised and ordered. The app shell already shows the WhatsApp button on guest
// screens, so this screen does not add another one. Every venue, meal, price,
// prep time and section comes from the menu API; nothing here is sample data. When
// no venue takes app orders, the Food empty design shows instead.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/catalog/catalog.dart';
import '../../../shared/hotel/application/public_settings_providers.dart';
import '../../../app/navigation/open_target.dart';
import '../../../shared/clock/app_clock.dart';
import '../../../shared/format/ugx.dart';
import '../../../shared/screens/home/tile_grid.dart';
import '../../../shared/live/live_view.dart';
import '../../../shared/screens/parts/screen_list_view.dart';
import '../../../shared/screens/screen_layout.dart';
import '../../../shared/ui/card/igongo_card.dart';
import '../../../shared/ui/message/state_message.dart';
import '../../../shared/ui/photo/guest_photos.dart';
import '../../../shared/theme/theme.dart';
import '../../../shared/ui/section/section_header.dart';
import '../../../shared/ui/toast/igongo_toast.dart';
import '../application/menu_filter_providers.dart';
import '../application/orders_providers.dart';
import '../application/selected_outlet_provider.dart';
import '../domain/item_stars.dart';
import '../domain/menu_item.dart';
import '../domain/order_type.dart';
import '../domain/ordering_rules.dart';
import '../domain/outlet.dart';
import '../domain/venue_hours.dart';
import 'dish/dish_gallery.dart';
import 'food_home/dish_card.dart';
import '../application/dining_mode_provider.dart';
import 'food_home/category_pills.dart';
import 'food_home/dining_mode_switch.dart';
import 'food_home/empty/food_empty_view.dart';
import 'food_home/food_search_bar.dart';
import 'food_home/food_section_title.dart';
import 'food_home/food_top_bar.dart';
import 'food_home/venue_card.dart';
import 'food_home/venue_row.dart';
import 'item_page.dart';

/// The guest's food ordering screen.
class OrderFoodScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const OrderFoodScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  /// A venue's photo: the thumbnail the restaurant set in Menus first. Until a
  /// restaurant has one, Kaahwa Kanuzire shows its built-in photo, and any other venue shows the placeholder.
  static String? _venuePhoto(Outlet o) {
    // Step 1: the thumbnail from the server, when the restaurant has one.
    if (o.photoUrl != null) return o.photoUrl;
    // Step 2: Kaahwa Kanuzire is matched by name, until its own photo is uploaded.
    if (o.name.toLowerCase().contains('kaahwa')) return GuestPhotos.hotelKaahwaKanuzire;
    return null;
  }

  /// Words for the order types a venue takes, shown as small tags on its card.
  static List<String> _badgesOf(Outlet o, OrderingRules? rules) => [
    for (final t in rules?.typesAt(o.key) ?? const <String>[]) orderTypeWords(t),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) => LiveView<List<Outlet>>(
    screenName: screen.spec.name,
    value: ref.watch(outletsProvider),
    onRetry: () => ref.invalidate(outletsProvider),
    sample: (_) => screenLayout(screen),
    builder: (context, outlets, _) {
      // Step 1: no outlet takes app orders yet, so the Food empty design shows.
      if (outlets.isEmpty) return const FoodEmptyView();
      // Step 2: the venue on screen (the guest's pick, or the first venue until a choice is made).
      final chosen = ref.watch(selectedOutletProvider);
      final outletKey = outlets.any((o) => o.key == chosen) ? chosen! : outlets.first.key;
      final venue = outlets.firstWhere((o) => o.key == outletKey, orElse: () => outlets.first);
      // Step 3: the live menu for that venue, the guests' stars, the search, the section choice and the venue rules.
      final menu = ref.watch(menuProvider(outletKey));
      final stars = ref.watch(starsProvider).valueOrNull ?? const <String, ItemStars>{};
      final query = ref.watch(menuSearchProvider).trim().toLowerCase();
      final category = ref.watch(menuCategoryProvider);
      final rules = ref.watch(orderingRulesProvider).valueOrNull;
      return Column(
        children: [
          // Step 4: the top bar: the venue on screen, and the round button that opens past orders.
          // The hotel's address from the admin is the location line; it stays empty until the admin sets one.
          FoodTopBar(
            venue: venue.name,
            location: ref.watch(publicSettingsProvider).valueOrNull?.hotel.address,
            onHistory: () => openTarget(context, 'S62-09'),
          ),
          Expanded(
            child: ScreenListView(
              children: [
                // Step 5: the search row with the filter button.
                Padding(
                  padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
                  child: FoodSearchBar(
                    onChanged: (text) => ref.read(menuSearchProvider.notifier).set(text),
                    onFilter: () => showIgongoToast(context, 'Filters are coming soon.'),
                  ),
                ),
                // Step 3c: the dining switch (Dine-in, Deli very, Takeaway) under the search row.
                Padding(
                  padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
                  child: DiningModeSwitch(
                    selected: ref.watch(diningModeProvider),
                    onSelected: (type) => ref.read(diningModeProvider.notifier).set(type),
                  ),
                ),
                // Step 5b: the chosen restaurant's photos (swipe to see each), and a notice when it is shut for now.
                if (venue.photos.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
                    child: DishGallery(photoUrls: venue.photos, height: 180),
                  ),
                if (!venue.open)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
                    child: Text(
                      venue.closedNote ??
                          '${venue.name} is closed right now. You can schedule an order for when it opens.',
                      style: context.text.bodyMedium,
                    ),
                  ),
                // Step 6: the Resort Venues row, from the real outlets; tapping one shows its menu.
                Padding(
                  padding: const EdgeInsets.only(top: IgongoSpace.lg),
                  child: VenueRow(
                    itemCount: outlets.length,
                    itemBuilder: (_, i, _) {
                      final o = outlets[i];
                      return VenueCard(
                        name: o.name,
                        detail: o.open ? 'Open for app orders' : 'Closed now',
                        badges: _badgesOf(o, rules),
                        selected: o.key == outletKey,
                        photo: _venuePhoto(o),
                        // The hotel's own line about the venue, and today's hours from the API (null when always open).
                        description: o.description,
                        hoursLabel: todaysHoursLabel(o.hours, ref.read(clockProvider)().toUtc()),
                        onTap: () {
                          ref.read(menuCategoryProvider.notifier).set(null);
                          ref.read(selectedOutletProvider.notifier).choose(o.key);
                        },
                      );
                    },
                  ),
                ),
                // Step 7: the menu under the venues: the pills, the sections, or the coming-soon and no-match states.
                ...menu.when(
                  loading: () => [const LinearProgressIndicator()],
                  error: (e, _) => [Padding(padding: const EdgeInsets.all(IgongoSpace.lg), child: Text('$e'))],
                  data: (all) => _menuChildren(
                    context,
                    ref,
                    all,
                    outletKey: outletKey,
                    query: query,
                    category: category,
                    stars: stars,
                  ),
                ),
                // Step 8: a little room under the last card.
                const SizedBox(height: IgongoSpace.xl),
              ],
            ),
          ),
        ],
      );
    },
  );

  /// The widgets under the venues: the section pills, then each section's meals,
  /// then the unavailable dishes. Returns the "menu coming soon" state when the
  /// menu has no dishes yet.
  static List<Widget> _menuChildren(
    BuildContext context,
    WidgetRef ref,
    List<MenuItem> all, {
    required String outletKey,
    required String query,
    required String? category,
    required Map<String, ItemStars> stars,
  }) {
    // Step 1: keep only real dishes; containers are sold at takeaway checkout, not shown here.
    final dishes = [
      for (final i in all)
        if (!i.isContainer) i,
    ];
    // Step 2: a menu with no dishes yet shows the "Menu coming soon" state.
    if (dishes.isEmpty) {
      return [
        StateMessage(
          icon: Icons.menu_book_outlined,
          colour: context.palette.textMuted,
          title: 'Menu coming soon',
          message: 'Our chefs are curating seasonal treats for you. Check back soon.',
        ),
      ];
    }
    // Step 3: the section names in menu order, which become the pills.
    final sections = {for (final i in dishes) i.section}.toList();
    // Step 4: the dishes that match the chosen pill and the search words.
    final matched = [
      for (final i in dishes)
        if ((category == null || i.section == category) && (query.isEmpty || i.name.toLowerCase().contains(query))) i,
    ];
    final unavailable = [
      for (final i in matched)
        if (!i.available) i,
    ];
    return [
      // Step 5: the section pills, when there is more than one section.
      if (sections.length > 1)
        Padding(
          padding: const EdgeInsets.only(top: IgongoSpace.md),
          child: CategoryPills(
            labels: ['All', ...sections],
            selected: category ?? 'All',
            onSelected: (l) => ref.read(menuCategoryProvider.notifier).set(l == 'All' ? null : l),
          ),
        ),
      if (matched.isEmpty)
        const Padding(padding: EdgeInsets.all(IgongoSpace.lg), child: Text('No dish matches your search.')),
      // Step 6: each section's meals that are on today, under the section's own heading.
      for (final section in sections.where((s) => category == null || s == category))
        ..._sectionWidgets(
          context,
          section,
          [
            for (final i in matched)
              if (i.section == section) i,
          ],
          outletKey,
          stars,
        ),
      // Step 7: out-of-stock dishes last, dimmed, in a "Not available" card.
      ..._unavailableWidgets(unavailable),
    ];
  }

  /// One section: its heading with the count of dishes on today, then a meal card
  /// for each. Returns nothing when no dish in the section is on today.
  static List<Widget> _sectionWidgets(
    BuildContext context,
    String section,
    List<MenuItem> items,
    String outletKey,
    Map<String, ItemStars> stars,
  ) {
    // Step 1: only the dishes on today are shown as meal cards.
    final onToday = [
      for (final i in items)
        if (i.available) i,
    ];
    if (onToday.isEmpty) return const [];
    final n = onToday.length;
    // Step 2: the section's title, then its dishes as a two-column grid of dish cards (design).
    return [
      FoodSectionTitle(title: section, trailing: '$n ${n == 1 ? 'dish' : 'dishes'} available'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
        child: TileGrid(
          children: [
            for (final i in onToday)
              DishCard(
                name: i.name,
                amount: ugxAmount(i.price),
                prepLabel: i.prepMinutes > 0 ? '${i.prepMinutes}m' : null,
                tag: i.tags.isEmpty ? null : i.tags.first,
                photo: i.photoUrl,
                onOpen: () => openItemPage(context, i, outletKey),
              ),
          ],
        ),
      ),
    ];
  }

  /// The "Not available" card for dishes that are out for today; empty when none are.
  static List<Widget> _unavailableWidgets(List<MenuItem> unavailable) {
    // Step 1: nothing to show when every matched dish is on today.
    if (unavailable.isEmpty) return const [];
    return [
      const SectionHeader('Not available'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
        child: IgongoCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Step 2: each out-of-stock dish, dimmed, with its price.
              for (final i in unavailable)
                Opacity(
                  opacity: 0.5,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: IgongoSpace.xs),
                    child: Text('${i.name} · ${ugx(i.price)}'),
                  ),
                ),
            ],
          ),
        ),
      ),
    ];
  }
}
