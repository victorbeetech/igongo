// The quick actions under the hero card, from the super admin's home settings.
// They sit in one row of equal cards, as the design shows (three across). With more than
// three, the row scrolls sideways by swiping. Each card is the same size, taken from the tokens.
// [onOpen] opens the screen for an action.

import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shared/home_content/domain/home_quick_action.dart';
import '../../../../../shared/home_content/presentation/home_icons.dart';
import 'guest_quick_action.dart';
import 'guest_service_placeholder_page.dart';

/// The row of quick-action cards on the guest home.
class GuestQuickActions extends StatelessWidget {
  /// Creates the row from the actions the super admin switched on; [onOpen] receives the screen ID to open.
  const GuestQuickActions({super.key, required this.items, required this.onOpen});

  /// The actions to show, in order.
  final List<HomeQuickAction> items;

  /// Called with the screen ID of the tapped action.
  final void Function(String screenId) onOpen;

  /// The number of cards that fit across the row without scrolling.
  static const _visibleCards = 3;

  /// Opens the coming-soon page for a service that has no screen yet.
  static void _openPlaceholder(BuildContext context, String title) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => GuestServicePlaceholderPage(title: title)));
  }

  @override
  Widget build(BuildContext context) {
    // Step 1: size the cards so three fit across the row between the side gutters and the gaps.
    return LayoutBuilder(
      builder: (context, constraints) {
        const gutters = IgongoSpace.lg * 2;
        const gaps = IgongoSpace.xs * (_visibleCards - 1);
        final cardWidth = (constraints.maxWidth - gutters - gaps) / _visibleCards;
        // Step 2: one card per action, in the order set. A blank screen ID opens the coming-soon page.
        return SizedBox(
          height: IgongoQuickAction.height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(width: IgongoSpace.xs),
            itemBuilder: (context, i) {
              final a = items[i];
              // Step 3: each card is the same width and height, so none grows to fit its text.
              return SizedBox(
                width: cardWidth,
                child: GuestQuickAction(
                  icon: homeIconFor(a.icon),
                  title: a.title,
                  subtitle: a.subtitle,
                  onTap: () => a.screenId.isEmpty ? _openPlaceholder(context, a.title) : onOpen(a.screenId),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
