// The Food tab's empty design: shown while no outlet takes app orders yet. It keeps
// the full layout (top bar, search row, section pills, the Resort Venues strip and
// a grid of template dish cards) so the screen looks finished, with no sample data.
// It waits for the super admin to add outlets and dishes through the API.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../../shared/ui/card/igongo_card.dart';
import '../../../../../shared/ui/section/section_header.dart';
import '../../../../../shared/ui/toast/igongo_toast.dart';
import '../../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../../shared/screens/home/tile_grid.dart';
import '../food_search_bar.dart';
import '../food_top_bar.dart';
import '../food_section_title.dart';
import '../farm_tip.dart';
import 'food_template_dish_card.dart';

/// How many template dish cards show in the empty grid.
const int kTemplateDishCount = 4;

/// The empty Food tab: header, outlet area and template dish cards, with a note saying the menu is coming.
class FoodEmptyView extends StatelessWidget {
  /// Creates the empty view.
  const FoodEmptyView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    // Step 1: the top bar has no venue yet, so it shows a neutral label.
    return Column(
      children: [
        const FoodTopBar(venue: 'Menu coming soon'),
        Expanded(
          child: ScreenListView(
            children: [
              // Step 2: the search row, disabled until there are dishes to search.
              Padding(
                padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
                child: FoodSearchBar(
                  onChanged: (_) {},
                  onFilter: () => showIgongoToast(context, 'Filters are coming soon.'),
                ),
              ),
              // Step 3: the outlet area, with a clear note that outlets appear when the hotel adds them.
              Padding(
                padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.lg, IgongoSpace.lg, 0),
                child: IgongoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: IgongoSpace.xs,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.storefront_outlined, color: p.primaryText),
                          const SizedBox(width: IgongoSpace.sm),
                          Expanded(
                            child: Text(
                              'Resort venues',
                              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: p.text),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'No outlet takes app orders yet. Venues will appear here once the hotel opens them for app orders.',
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              // Step 4: the section title, then the template grid, two cards to a row.
              const FoodSectionTitle(title: "Chef's Signatures", subtitle: 'Dishes will appear here'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
                child: TileGrid(children: [for (var i = 0; i < kTemplateDishCount; i++) const FoodTemplateDishCard()]),
              ),
              // Step 5: a short line under the grid says the menu is waiting for the hotel.
              const SectionHeader('Menu'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
                child: Text(
                  'The menu is empty for now. Dishes and prices appear here once the hotel adds them.',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ),
              // Step 6: the farm note keeps the page's usual footer.
              const Padding(
                padding: EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.xl, IgongoSpace.lg, 0),
                child: FarmTip(),
              ),
              const SizedBox(height: IgongoSpace.xl),
            ],
          ),
        ),
      ],
    );
  }
}
