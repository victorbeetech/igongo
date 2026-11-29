// The "From our kitchen" block: a grid of dish cards, two to a row and two rows high,
// so at most four dishes show on the guest home. Guests reach more dishes with the
// "Full menu" link above the grid. Dishes come from the first outlet's menu in the API
// (only items on today and not containers). While loading, or when there are no
// dishes, placeholder cards keep the same layout. Fewer dishes leave the spare space
// empty, with no gaps between the cards that are there.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/format/ugx.dart';
import '../../../../m62_food_ordering/application/cart_controller.dart';
import '../../../../m62_food_ordering/application/orders_providers.dart';
import '../../../../m62_food_ordering/domain/menu_item.dart';
import '../../../../m62_food_ordering/presentation/item_page.dart';
import 'guest_dish_card.dart';

/// The grid of dish cards on the guest home: up to four cards, two per row.
class GuestDishRow extends ConsumerWidget {
  /// Creates the grid.
  const GuestDishRow({super.key});

  /// The most dishes the home shows; the rest are reached through "Full menu".
  static const _maxCards = 4;

  /// How many cards sit in one row of the grid.
  static const _perRow = 2;

  /// The tags on the placeholder cards, as the design shows them (words only, no data).
  static const _placeholderTags = ['Best seller', 'Chef specialty', 'Wood smoked'];

  /// Demo pictures for the placeholder cards, one per card, from the owner's photos.
  static const _placeholderAssets = [
    'assets/photos/food-dish.jpg',
    'assets/photos/food-fish-plated.jpg',
    'assets/photos/outlet-restaurant.jpg',
  ];

  /// The tag on real dishes until the menu API carries a tag.
  static const _realTag = 'On the menu';

  /// The rating and prep time are dashes until the menu API carries them.
  static const _placeholderRating = '— (—)';
  static const _placeholderPrepTime = '— mins';

  /// The gap between two cards in a row, and between the rows.
  static const _gap = IgongoSpace.md;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: the first outlet, then its available dishes (containers are not dishes).
    final outlet = ref.watch(outletsProvider).valueOrNull?.firstOrNull;
    final items = outlet == null
        ? const <MenuItem>[]
        : [
            for (final i in ref.watch(menuProvider(outlet.key)).valueOrNull ?? const <MenuItem>[])
              if (i.available && !i.isContainer) i,
          ];

    // Step 2: real dishes when there are any, capped at four; otherwise placeholder cards.
    final cards = items.isEmpty
        ? [
            for (var i = 0; i < _placeholderTags.length; i++)
              GuestDishCard(
                name: 'Dish name',
                description: 'Dishes will appear here',
                price: 'UGX —',
                tag: _placeholderTags[i],
                rating: _placeholderRating,
                prepTime: _placeholderPrepTime,
                asset: _placeholderAssets[i],
              ),
          ]
        : [
            for (final item in items.take(_maxCards))
              GuestDishCard(
                name: item.name,
                description: item.description ?? '',
                price: ugx(item.price),
                tag: _realTag,
                rating: _placeholderRating,
                prepTime: _placeholderPrepTime,
                onTap: () {
                  // Opening a dish sets its outlet as the cart's, then opens the dish page.
                  ref.read(cartProvider.notifier).useOutlet(outlet!.key);
                  openItemPage(context, item);
                },
              ),
          ];

    // Step 3: lay the cards out in rows of two, then stack the rows with a gap between them.
    final rows = <Widget>[];
    for (var start = 0; start < cards.length; start += _perRow) {
      // Step 3a: the cards for this row; a lone last card keeps the right half empty.
      final rowCards = cards.skip(start).take(_perRow).toList();
      if (rows.isNotEmpty) rows.add(const SizedBox(height: _gap));
      // Step 3b: the row is as tall as its tallest card (a larger text size makes cards taller),
      // and both cards in the row are stretched to that height so their bottoms line up.
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _perRow; i++) ...[
                if (i > 0) const SizedBox(width: _gap),
                // Step 3c: each card takes half the row's width, or nothing when there is no card.
                Expanded(child: i < rowCards.length ? rowCards[i] : const SizedBox.shrink()),
              ],
            ],
          ),
        ),
      );
    }

    // Step 4: the grid, with the page's edge margins, and a screen-reader label for the block.
    return Semantics(
      label: 'Meals to order',
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: rows),
      ),
    );
  }
}
