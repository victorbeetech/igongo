// Puts a screen inside the app frame: the red app bar with Search (and
// Preview for the super admin only), the menu, the bottom bar, the floating
// WhatsApp button for guests, and the offline banner. There is no client view: one account is one kind.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/catalog/catalog.dart';
import '../../shared/contact/whatsapp_float_button.dart';
import '../../shared/home_content/application/home_content_provider.dart';
import '../../shared/layout/igongo_scaffold.dart';
import '../../shared/preferences/preferences.dart';
import '../../shared/session/guest_view.dart';
import '../../shared/session/session_controller.dart';
import '../../shared/session/staff_view.dart';
import '../../shared/states/view_state.dart';
import '../../shared/ui/banner/status_banner.dart';
import '../navigation/open_target.dart';
import '../preview/preview_sheet.dart';
import '../router/view_rules.dart';
import 'bottom_bar.dart';
import 'chrome_rules.dart';
import 'role_drawer.dart';

/// The app frame around one screen's [body].
class AppShell extends ConsumerWidget {
  /// Creates the frame for [spec].
  const AppShell({super.key, required this.spec, required this.body});

  /// The screen inside the frame.
  final ScreenSpec spec;

  /// The screen's content.
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = PreferencesScope.of(context);
    final signedIn = ChromeRules.signedIn(spec);
    // Step 1b: a signed-in guest sees the guest tabs, not the staff menu. Preview and signed-out builds keep the menu.
    final session = ref.watch(sessionProvider).valueOrNull;
    final guestOnly = showsGuestApp(session, staffView: ref.watch(staffViewProvider));
    // Step 1a: a guest's home (signed in, or a real visitor) has no app bar: its own header, with the
    // greeting and the bell, sits where the "Home" title was.
    final guestHome = spec.id == 'S00-21' && (guestOnly || (session == null && !ViewRules.previewOn(prefs, session)));
    // Step 1a-2: a signed-in guest's My profile (Me tab) has no app bar either: its red banner
    // runs under the status bar and acts as the app bar, with safe-area spacing for the title.
    final guestProfile = spec.id == 'S00-31' && guestOnly;
    // Step 1a-3: a signed-in guest's Food tab (S62-01) draws its own one-row top bar (the venue).
    // Food home (S62-01) draws its own top row (the venue, its location and past orders), so the app bar is hidden for everyone there.
    final foodHome = spec.id == 'S62-01';
    // Step 1a-4: a signed-in guest's Updates (S00-28) draws its own top row (logo, bell, photo), so the app bar is hidden there.
    final guestUpdates = spec.id == 'S00-28' && guestOnly;
    // Step 1: the banner: offline when the preview says so.
    final banners = [
      if (prefs.state == ViewState.offline)
        StatusBanner(
          tone: BannerTone.offline,
          message: "You're offline. Saved items show; new ones sync later.",
          action: 'Sync status',
          onAction: () => openTarget(context, 'S00-40'),
        ),
    ];
    // Step 2: the frame, with the menu and bottom bar only once signed in.
    return IgongoScaffold(
      title: spec.id == 'S00-21' ? 'Home' : spec.name,
      banners: banners,
      // The Bookings home (S67-01) draws its own slideshow at the top, so a guest sees no app bar there.
      showAppBar:
          !guestHome &&
          !guestProfile &&
          !foodHome &&
          !guestUpdates &&
          !(spec.id == 'S67-01' && guestOnly) &&
          !ChromeRules.drawsOwnTop(spec),
      // Step 3: tab screens never show a Back arrow; pushed pages do.
      isTab: signedIn && bottomBarTabIds(ref).contains(spec.id),
      body: body,
      drawer: signedIn && !guestOnly ? const RoleDrawer() : null,
      bottomBar: signedIn ? BottomBar(currentId: spec.id) : null,
      // Step 4: the one floating WhatsApp button, in the bottom corner on every guest screen.
      // The super admin can switch it off in the home settings (on until the settings load).
      floatingAction: (guestOnly || guestHome) && (ref.watch(homeContentProvider).valueOrNull?.whatsappOn ?? true)
          ? const WhatsappFloatButton()
          : null,
      actions: [
        // Search joins real accounts once it is live (docs/APP-WIRING.md).
        if (signedIn && ViewRules.previewOn(prefs, ref.watch(sessionProvider).valueOrNull))
          IconButton(tooltip: 'Search', icon: const Icon(Icons.search), onPressed: () => openTarget(context, 'S00-25')),
        // The Preview panel is the super admin's only (and design review builds').
        if (ViewRules.canPreview(prefs, ref.watch(sessionProvider).valueOrNull))
          IconButton(tooltip: 'Preview', icon: const Icon(Icons.tune), onPressed: () => showPreviewSheet(context)),
      ],
    );
  }
}
