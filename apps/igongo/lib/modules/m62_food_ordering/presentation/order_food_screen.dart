// S62-01..08 The Food tab, live, built from the approved design. Layout, top to
// bottom: the location strip with Switch, the search row with the filter button,
// the Resort Venues row, the section pills, then each section's meals with a View
// dish button, the out-of-stock dishes, and the Your order bar while the cart has
// dishes. The app shell already shows the WhatsApp button on guest screens, so
// this screen does not add another one. Every venue, meal, price, prep time and
// section comes from the menu API. The design's sample dishes, prices, hours and
// image placeholders are never shown. Signed out, the prototype design shows.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/catalog/catalog.dart';
import '../../../shared/format/ugx.dart';
import '../../../shared/live/live_view.dart';
import '../../../shared/screens/parts/screen_list_view.dart';
import '../../../shared/screens/screen_layout.dart';
import '../../../shared/theme/theme.dart';
import '../../../shared/ui/card/igongo_card.dart';
import '../../../shared/ui/message/state_message.dart';
import '../../../shared/ui/photo/guest_photos.dart';
import '../../../shared/ui/section/section_header.dart';
import '../../../shared/ui/toast/igongo_toast.dart';
import '../application/cart_controller.dart';
import '../application/orders_providers.dart';
import '../domain/cart_total.dart';
import '../domain/item_stars.dart';
import '../domain/menu_item.dart';
import '../domain/ordering_rules.dart';
import '../domain/order_type.dart';
import '../domain/outlet.dart';
import 'checkout_sheet.dart';
import 'food_home/category_pills.dart';
import 'food_home/food_location_strip.dart';
import 'food_home/food_search_bar.dart';
import 'food_home/food_section_title.dart';
import 'food_home/meal_card.dart';
import 'food_home/order_summary_bar.dart';
import 'food_home/venue_card.dart';
import 'food_home/venue_row.dart';
import 'food_home/venue_switch_sheet.dart';
import 'item_page.dart';

/// The guest's food ordering screen.
class OrderFoodScreen extends ConsumerWidget {
  /// Creates the screen for [screen].
  const OrderFoodScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  /// Opens [sheet] from the bottom.
  static Future<void> _open(BuildContext context, Widget sheet) =>
      showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (_) => sheet);

  /// A venue's photo: the venue's own photo from the API when it has one. Kaahwa
  /// Kanuzire falls back to the hotel photo until its photo is set in the API.
  static String? _venuePhoto(Outlet o) {
    // Step 1: the photo from the API wins.
    if (o.photoUrl != null) return o.photoUrl;
    // Step 2: the one venue without an API photo keeps the hotel photo, matched by name.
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
      // Step 1: no venue takes app orders yet, so the screen shows the "resting" state only.
      if (outlets.isEmpty) {
        return StateMessage(
          icon: Icons.storefront_outlined,
          colour: context.palette.textMuted,
          title: 'Kitchens rest & prep',
          message: 'Restaurants will appear here once the hotel opens them for app orders.',
        );
      }
      // Step 2: the cart, its dish count and total, and the venue it orders from (the first one until a choice is made).
      final cart = ref.watch(cartProvider);
      final count = ref.watch(cartCountProvider);
      final total = cartTotalOf(cart);
      final outletKey = outlets.any((o) => o.key == cart.outlet) ? cart.outlet! : outlets.first.key;
      final venue = outlets.firstWhere((o) => o.key == outletKey, orElse: () => outlets.first);
      // Step 3: the live menu for that venue, the guests' stars, the search, the section choice and the venue rules.
      final menu = ref.watch(menuProvider(outletKey));
      final stars = ref.watch(starsProvider).valueOrNull ?? const <String, ItemStars>{};
      final query = ref.watch(menuSearchProvider).trim().toLowerCase();
      final category = ref.watch(menuCategoryProvider);
      final rules = ref.watch(orderingRulesProvider).valueOrNull;
      return Column(
        children: [
          // Step 4: the location strip; Switch opens the venue list and makes the chosen venue the cart's venue.
          FoodLocationStrip(
            venue: venue.name,
            onSwitch: () => _open(
              context,
              VenueSwitchSheet(
                venues: outlets,
                selected: outletKey,
                onPick: (key) {
                  ref.read(menuCategoryProvider.notifier).set(null);
                  ref.read(cartProvider.notifier).useOutlet(key);
                },
              ),
            ),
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
                // Step 6: the Resort Venues row, from the real outlets; tapping one makes it the cart's venue.
                Padding(
                  padding: const EdgeInsets.only(top: IgongoSpace.lg),
                  child: VenueRow(
                    itemCount: outlets.length,
                    itemBuilder: (_, i, _) {
                      final o = outlets[i];
                      return VenueCard(
                        name: o.name,
                        detail: 'Open for app orders',
                        badges: _badgesOf(o, rules),
                        selected: o.key == outletKey,
                        photo: _venuePhoto(o),
                        onTap: () {
                          ref.read(menuCategoryProvider.notifier).set(null);
                          ref.read(cartProvider.notifier).useOutlet(o.key);
                        },
                      );
                    },
                  ),
                ),
                // Step 7: the menu under the venues, or the menu-coming-soon and no-match states.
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
                // Step 8: room so the last card clears the Your order bar.
                const SizedBox(height: 120),
              ],
            ),
          ),
          // Step 9: the Your order bar, only while the cart has dishes.
          if (count > 0)
            OrderSummaryBar(count: count, total: total, onView: () => _open(context, const CheckoutSheet())),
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
          ref,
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

  /// One section: its heading, then a meal card for each dish that is on today.
  /// Returns nothing when no dish in the section is on today.
  static List<Widget> _sectionWidgets(
    BuildContext context,
    WidgetRef ref,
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
    return [
      FoodSectionTitle(title: section, count: onToday.length),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
        child: Column(
          children: [
            // Step 2: one meal card per dish; View dish makes the venue the cart's and opens the dish page.
            for (final i in onToday)
              Padding(
                padding: const EdgeInsets.only(bottom: IgongoSpace.sm),
                child: MealCard(
                  name: i.name,
                  price: ugx(i.price),
                  description: i.description ?? stars[i.id]?.words,
                  photo: i.photoUrl,
                  prepMinutes: i.prepMinutes,
                  onView: () {
                    ref.read(cartProvider.notifier).useOutlet(outletKey);
                    openItemPage(context, i);
                  },
                ),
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
