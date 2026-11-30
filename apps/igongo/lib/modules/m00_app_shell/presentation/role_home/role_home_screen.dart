// S00-21 Role home: built from the person's role at run time. The tiles come
// from the role (the super admin edits them in the layout editor), so a new
// role works without an app update. Guests get the redesigned home (the guest/ folder),
// whose stories, quick actions and dish row follow the super admin's home settings, and whose hero follows the banners.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/bookings/application/bookings_providers.dart';
import '../../../../shared/bookings/domain/offering.dart';
import '../../../../shared/bookings/presentation/home/experience_style.dart';
import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/services/services_experiences.dart';
import '../../../../shared/services/services_navigation.dart';
import '../../../../shared/services/services_place.dart';
import '../../../../shared/home_content/application/home_content_provider.dart';
import '../../../../shared/home_content/domain/home_content.dart';
import '../../../../shared/session/session_controller.dart';
import '../../../../shared/screens/home/tile_grid.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/icons/module_icons.dart';
import '../../../../shared/ui/section/section_header.dart';
import '../../../../shared/ui/tile/home_tile.dart';
import 'guest/guest_hero_section.dart';
import 'guest/guest_contact_footer.dart';
import 'guest/guest_dish_section.dart';
import 'guest/guest_did_you_know.dart';
import 'guest/guest_experience.dart';
import 'guest/guest_experience_grid.dart';
import 'guest/guest_section_title.dart';
import 'guest/guest_services_sheet.dart';
import 'guest/guest_whatsapp_strip.dart';
import 'guest/guest_status_strip.dart';
import '../../../../shared/nfc/scan_mode_tiles.dart';
import 'guest/guest_top_bar.dart';
import 'role_header.dart';
import 'staff_base/staff_home_header.dart';
import 'staff_base/staff_pulse_card.dart';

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
    // Step 0: the guest home's content from the super admin's settings; nothing from the section until it loads.
    final home = ref.watch(homeContentProvider).valueOrNull ?? HomeContent.empty;
    // Step 0b: the grid's tiles: the super admin's quick actions when on, else the services catalogue (one card per service).
    final services = ref.watch(offeringsProvider(servicesPlace)).valueOrNull ?? const <Offering>[];
    final experiences = role.isClient
        ? (home.showQuickActions
              ? [
                  for (final a in home.quickActions)
                    GuestExperience(
                      label: a.title,
                      subtitle: a.subtitle,
                      icon: ModuleIcons.of(a.icon),
                      screenId: a.screenId,
                      imageUrl: a.imageUrl,
                    ),
                ]
              : [
                  for (final o in services)
                    GuestExperience(
                      label: o.name,
                      subtitle: (o.description ?? '').isEmpty ? servicesKindLabel(o) : o.description!,
                      icon: experienceIcon(servicesIconKey(o)),
                      screenId: servicesEntryId,
                      imageUrl: '',
                    ),
                ])
        : const <GuestExperience>[];
    return ScreenListView(
      children: [
        // Step 1: the greeting. Guests get the top row (with the Wi-Fi and bell) and the status strip.
        if (role.isClient) ...[
          // Step 1a: the top row sits below the status bar and any notch, so it is never hidden under them.
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
              child: GuestTopBar(name: name, onBell: () => screen.open('S00-28')),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.sm, IgongoSpace.lg, 0),
            child: GuestStatusStrip(),
          ),
        ] else if (session != null) ...[
          // Step 1a: the staff header and the base pulse card, as the Everyone base portal design shows.
          StaffHomeHeader(session: session, onBell: () => screen.open('S00-28')),
          const SizedBox(height: IgongoSpace.md),
          StaffPulseCard(session: session, roleName: role.name, tileCount: role.tiles.length),
        ] else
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
          // Step 2: the banner carousel (the super admin's banners), then the WhatsApp assistance strip.
          Padding(
            padding: const EdgeInsets.only(top: IgongoSpace.sm),
            child: GuestHeroSection(screen: screen),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, 0),
            child: GuestWhatsappStrip(),
          ),
          // Step 3: the resort experiences: the super admin's quick actions when on, else the guest role's tiles (up to nine).
          GuestSectionTitle(
            'Resort Experiences',
            action: 'See more services',
            onAction: () => showGuestServicesSheet(context, items: experiences, onOpen: (id) => _open(context, id)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg),
            child: GuestExperienceGrid(items: experiences, onOpen: (id) => _open(context, id)),
          ),
          // Step 4: the dishes from the API in a two-column grid, with the link to the full menu.
          if (home.restaurantOn)
            Padding(
              padding: const EdgeInsets.only(top: IgongoSpace.lg),
              child: GuestDishSection(onFullMenu: () => screen.open('S62-01')),
            ),
          // Step 5: the heritage card, from the first enabled story; hidden when there is none.
          if (home.stories.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.lg, IgongoSpace.lg, 0),
              child: GuestDidYouKnow(story: home.stories.first),
            ),
          // Step 6: the contact footer.
          const Padding(padding: EdgeInsets.all(IgongoSpace.lg), child: GuestContactFooter()),
        ] else ...[
          // Staff: the role's tiles, then the staff shortcuts.
          const SectionHeader('Operational Tiles'),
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
          // The NFC scan modes: pick one, then every tap on a card does it (meals, clock, who holds a card).
          const SectionHeader('NFC scan'),
          const ScanModeTiles(),
        ],
      ],
    );
  }

  /// Opens what a Home card points to: the services list for a service card, else the screen by its number.
  void _open(BuildContext context, String id) {
    if (id == servicesEntryId) {
      openServiceList(context, screen);
    } else {
      screen.open(id);
    }
  }
}
