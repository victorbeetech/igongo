// The info page for one dish, opened by tapping its card. Top to bottom: the
// photo (with prep time), the overview card (section, name, price, description,
// tags and allergens), the customisation sections the restaurant set up (radio
// or checkbox), a note for the kitchen, and a bottom bar with the quantity and
// the Order now button. Order now checks the required picks, then opens
// checkout for this one dish: there is no cart. Every word and price comes from
// the menu API; the total is worked out from the picks and the quantity here.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/theme/theme.dart';
import '../../../shared/ui/toast/igongo_toast.dart';
import '../domain/dish_line.dart';
import '../domain/dish_pricing.dart';
import '../domain/menu_item.dart';
import '../domain/option_group.dart';
import '../domain/spice_level.dart';
import 'checkout_flow/open_checkout.dart';
import 'dish/dish_hero.dart';
import 'dish/dish_note_field.dart';
import 'dish/dish_option_section.dart';
import 'dish/dish_order_bar.dart';
import 'dish/dish_overview_card.dart';
import 'dish/dish_spice_picker.dart';
import 'dish/dish_top_bar.dart';

/// Opens [item]'s info page over the current screen (it has a Back arrow).
/// [outlet] is the venue the dish is ordered from.
Future<void> openItemPage(BuildContext context, MenuItem item, String outlet) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => ItemPage(item: item, outlet: outlet),
  ),
);

/// The info page for [item].
class ItemPage extends StatefulWidget {
  /// Creates the page for [item] from [outlet].
  const ItemPage({super.key, required this.item, required this.outlet});

  /// The dish.
  final MenuItem item;

  /// The venue the dish is ordered from.
  final String outlet;

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  /// Height of the photo, in logical pixels.
  static const _heroHeight = 300.0;

  /// The most dishes one order may hold for this dish.
  static const _maxQuantity = 20;

  /// Scroll position of the page, to show the name in the top bar.
  final _scroll = ScrollController();

  /// The guest's note for the kitchen on this dish.
  final _note = TextEditingController();

  /// How many dishes the guest wants.
  int _quantity = 1;

  /// The picked choice keys per option group.
  DishPicks _picks = {};

  /// The heat the guest wants, Mild unless changed.
  SpiceLevel _spice = SpiceLevel.mild;

  @override
  void dispose() {
    _scroll.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Sets the count, kept between 1 and [_maxQuantity].
  void _setQuantity(int quantity) => setState(() => _quantity = quantity.clamp(1, _maxQuantity));

  /// Picks [choice] in a single-choice (radio) group.
  void _choose(OptionGroup group, String choice) => setState(() => _picks = dishChoose(_picks, group, choice));

  /// Flips [choice] in a multi-choice (checkbox) group.
  void _toggle(OptionGroup group, String choice) => setState(() => _picks = dishTogglePick(_picks, group, choice));

  /// Order now: checks every required group has a pick, then opens checkout for this dish alone.
  Future<void> _orderNow() async {
    final item = widget.item;
    // Step 1: stop and say which required group still needs a pick.
    final missing = dishMissingRequired(item, _picks);
    if (missing.isNotEmpty) {
      showIgongoToast(context, 'Pick ${missing.first.name}.');
      return;
    }
    // Step 2: the one-dish order: the count, the picks, the unit price with them, and the kitchen note (heat first).
    final note = kitchenNote(_spice, _note.text);
    final line = DishLine(
      itemId: item.id,
      name: item.name,
      quantity: _quantity,
      options: dishOrderOptions(_picks),
      unitPrice: dishUnitPrice(item, _picks),
      notes: note,
    );
    // Step 3: checkout opens over this page. When the order is placed, this page closes too.
    final placed = await openCheckout(context, outlet: widget.outlet, lines: [line]);
    if (placed == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final palette = context.palette;
    final total = dishTotal(item, _picks, _quantity);
    return Scaffold(
      backgroundColor: palette.background,
      body: Stack(
        children: [
          // Layer 1: the scrolling page. Its bottom padding keeps the last section clear of the order bar.
          ListView(
            controller: _scroll,
            padding: const EdgeInsets.only(bottom: IgongoSpace.xxl * 4),
            children: [
              DishHero(
                photoUrls: item.galleryUrls,
                prepMinutes: item.prepMinutes,
                calories: item.calories,
                height: _heroHeight,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DishOverviewCard(item: item),
                    // The customisation sections, in the order the menu sets them.
                    for (final group in item.options) ...[
                      const SizedBox(height: IgongoSpace.lg),
                      DishOptionSection(
                        group: group,
                        picked: _picks[group.key] ?? const <String>{},
                        onChoose: (c) => _choose(group, c),
                        onToggle: (c) => _toggle(group, c),
                      ),
                    ],
                    const SizedBox(height: IgongoSpace.lg),
                    DishSpicePicker(picked: _spice, onPick: (s) => setState(() => _spice = s)),
                    const SizedBox(height: IgongoSpace.lg),
                    DishNoteField(controller: _note),
                  ],
                ),
              ),
            ],
          ),
          // Layer 2: the top bar floats over the photo.
          Positioned(top: 0, left: 0, right: 0, child: DishTopBar(onBack: () => Navigator.of(context).maybePop())),
          // Layer 3: the order bar sits at the bottom.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: DishOrderBar(
              quantity: _quantity,
              total: total,
              canAdd: item.available,
              onQuantity: _setQuantity,
              onOrder: _orderNow,
            ),
          ),
        ],
      ),
    );
  }
}
