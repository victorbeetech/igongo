// S00-21 Role home: built from the person's role at run time. The tiles come
// from the role (the super admin edits them in the layout editor), so a new
// role works without an app update. Guests get the redesigned home (the guest/ folder).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/session/session_controller.dart';
import '../../../../shared/screens/home/tile_grid.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/icons/module_icons.dart';
import '../../../../shared/ui/list_row/igongo_list_row.dart';
import '../../../../shared/ui/section/section_header.dart';
import '../../../../shared/ui/tile/home_tile.dart';
import 'guest/guest_contact_footer.dart';
import 'guest/guest_dish_section.dart';
import 'guest/guest_experience.dart';
import 'guest/guest_experience_grid.dart';
import 'guest/guest_offer_banner.dart';
import 'guest/guest_section_title.dart';
import 'guest/guest_top_bar.dart';
import 'guest/guest_whatsapp_strip.dart';
import 'guest_home_tiles.dart';
import 'role_header.dart';
import 'role_shortcuts.dart';

/// The home screen of the current role.
class RoleHomeScreen extends ConsumerWidget {
  /// Creates the role home for [screen].
  const RoleHomeScreen(this.screen, {super.key});

  /// The role home's context, which carries the role.
  final ScreenContext screen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = screen.role;
    final session = ref.watch(sessionProvider).valueOrNull;
    final name = session?.name;
    return ScreenListView(
      children: [
        // Step 1: the greeting. Guests get the top row (with search); staff get their role header.
        if (role.isClient)
          // Step 1a: the top row sits below the status bar and any notch, so it is never hidden under them.
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
              child: GuestTopBar(
                name: name,
                onBell: () => screen.open('S00-28'),
                onSearch: () => screen.open('S00-25'),
              ),
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(IgongoSpace.lg),
            child: RoleHeader(role: role, name: name),
          ),
        // Step 1b: browsing needs no account; booking and ordering ask to sign in.
        if (session == null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
            child: IgongoButton(
              label: 'Sign in or create an account',
              expand: true,
              onPressed: () => screen.open('S00-05'),
            ),
          ),
        if (role.isClient) ...[
          // Step 2: the guest's offer slot, the WhatsApp strip, then the resort experiences.
          const Padding(
            padding: EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
            child: GuestOfferBanner(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
            child: GuestWhatsappStrip(),
          ),
          // Step 3: the experience tiles come from the guest role's layout (up to nine).
          const GuestSectionTitle('Resort Experiences'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
            child: GuestExperienceGrid(
              items: [
                for (final tile in role.tiles)
                  if (!hiddenGuestTileIds.contains(tile.screenId))
                    GuestExperience(
                      label: shortTileLabel(tile.label),
                      // The subtitle comes from the guest tile list, with a fallback for new tiles.
                      subtitle: guestTileSubtitles[tile.screenId] ?? guestTileSubtitleFallback,
                      icon: ModuleIcons.of(tile.screenId.substring(1, 3)),
                      screenId: tile.screenId,
                    ),
              ],
              onOpen: (id) => screen.open(id),
            ),
          ),
          // Step 4: the dishes from the API, with the link to the full menu.
          Padding(
            padding: const EdgeInsets.only(top: IgongoSpace.lg),
            child: GuestDishSection(onFullMenu: () => screen.open('S62-01')),
          ),
          // Step 5: the contact footer.
          const Padding(
            padding: EdgeInsets.all(IgongoSpace.lg),
            child: GuestContactFooter(),
          ),
        ] else ...[
          // Staff: the role's tiles, then the staff shortcuts.
          const SectionHeader('Today'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
            child: TileGrid(
              children: [
                for (final tile in role.tiles)
                  HomeTile(
                    label: tile.label,
                    icon: ModuleIcons.of(tile.screenId.substring(1, 3)),
                    onTap: () => screen.open(tile.screenId),
                  ),
              ],
            ),
          ),
          const SectionHeader('Shortcuts'),
          for (final s in RoleShortcut.staff)
            IgongoListRow(
              title: s.label,
              leading: Icon(ModuleIcons.of(s.targetId.substring(1, 3))),
              onTap: () => screen.open(s.targetId),
            ),
        ],
      ],
    );
  }
}
