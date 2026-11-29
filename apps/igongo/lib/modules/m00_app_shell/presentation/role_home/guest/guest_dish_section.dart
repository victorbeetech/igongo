// "From Our Hearth": the first two dishes of the first outlet's menu from the API, with a
// link to the full menu. It shows a spinner while loading, a retry line on error, and a
// short line when the menu has no dishes today. Containers and unavailable items are left out.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/theme/theme.dart';
import '../../../../m62_food_ordering/application/selected_outlet_provider.dart';
import '../../../../m62_food_ordering/application/orders_providers.dart';
import '../../../../m62_food_ordering/domain/menu_item.dart';
import '../../../../m62_food_ordering/presentation/item_page.dart';
import 'guest_dish_tile.dart';

/// The dish block on the guest home. [onFullMenu] opens the whole menu.
class GuestDishSection extends ConsumerWidget {
  /// Creates the block.
  const GuestDishSection({super.key, required this.onFullMenu});

  /// Called when the "Full menu" link is tapped.
  final VoidCallback onFullMenu;

  /// How many dishes the home shows.
  static const int _shown = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    // Step 1: the first outlet, then its menu from the API.
    final outletsAsync = ref.watch(outletsProvider);
    final outlet = outletsAsync.valueOrNull?.firstOrNull;
    final menuAsync = outlet == null ? null : ref.watch(menuProvider(outlet.key));

    // Step 2: the header with the outlet's name under the title, and the full menu link.
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'From Our Hearth',
                style: context.text.titleLarge?.copyWith(color: p.primary, fontWeight: FontWeight.w700),
              ),
              if (outlet != null)
                Text(
                  'Signature tastes from ${outlet.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(color: p.textMuted),
                ),
            ],
          ),
        ),
        TextButton(
          onPressed: onFullMenu,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Full menu', style: context.text.labelMedium?.copyWith(color: p.primary, fontWeight: FontWeight.w700)),
              Icon(Icons.chevron_right, size: IgongoSpace.md, color: p.primary),
            ],
          ),
        ),
      ],
    );

    // Step 3: the body depends on the menu's state: loading, error, empty, or the dishes.
    final loading = outletsAsync.isLoading || (menuAsync?.isLoading ?? false);
    final failed = outletsAsync.hasError || (menuAsync?.hasError ?? false);
    final Widget body;
    if (loading) {
      body = const SizedBox(
        height: 220,
        child: Center(child: CircularProgressIndicator(semanticsLabel: 'Loading dishes')),
      );
    } else if (failed) {
      body = _Message(
        text: 'The menu could not load. Check your connection and try again.',
        onRetry: () {
          ref.invalidate(outletsProvider);
          if (outlet != null) ref.invalidate(menuProvider(outlet.key));
        },
      );
    } else {
      final items = [
        for (final i in menuAsync?.valueOrNull ?? const <MenuItem>[])
          if (i.available && !i.isContainer) i,
      ].take(_shown).toList();
      body = items.isEmpty
          ? const _Message(text: 'No dishes on the menu today.')
          : _DishPair(items: items, onOpen: (item) {
              // Opening a dish chooses its outlet, then opens the dish page.
              ref.read(selectedOutletProvider.notifier).choose(outlet!.key);
              openItemPage(context, item, outlet.key);
            });
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, const SizedBox(height: IgongoSpace.sm), body],
      ),
    );
  }
}

/// The two dish cards side by side, with an even gap between them.
class _DishPair extends StatelessWidget {
  /// Creates the pair for [items]; [onOpen] receives the tapped dish.
  const _DishPair({required this.items, required this.onOpen});

  /// The dishes to show, at most two.
  final List<MenuItem> items;

  /// Called with the dish whose View or Order button was tapped.
  final ValueChanged<MenuItem> onOpen;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) const SizedBox(width: IgongoSpace.sm),
        Expanded(child: GuestDishTile(item: items[i], onOpen: () => onOpen(items[i]))),
      ],
    ],
  );
}

/// A one-line message for the empty and error states, with an optional retry button.
class _Message extends StatelessWidget {
  /// Creates the message.
  const _Message({required this.text, this.onRetry});

  /// The words shown.
  final String text;

  /// Called by the Try again button; no button when null.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(IgongoSpace.md),
      decoration: BoxDecoration(color: p.surfaceAlt, borderRadius: BorderRadius.circular(IgongoRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: context.text.bodyMedium?.copyWith(color: p.textMuted)),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: Text('Try again', style: context.text.labelLarge?.copyWith(color: p.primary))),
        ],
      ),
    );
  }
}
