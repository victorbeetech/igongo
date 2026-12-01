// S00-31 My profile ("Me"), built to the guest design: the hotel banner with
// the theme and text size buttons, the guest's card with three stat tiles,
// the Resort Activity list, the Account & Security list, and the footer quote.
// For a guest the banner is also the app bar: it runs under the status bar.
// Staff accounts never see the activity rows, the stat tiles or delete.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/api/api_exception.dart';
import '../../data/account_actions.dart';
import '../../../../shared/catalog/catalog.dart';
import '../../../../shared/dialogs/delete_account/delete_account_dialog.dart';
import '../../../../shared/dialogs/sign_out/sign_out_dialog.dart';
import '../../../../shared/preferences/preferences.dart';
import '../../../../shared/screens/parts/screen_list_view.dart';
import '../../../../shared/session/guest_view.dart';
import '../../../../shared/session/session_controller.dart';
import '../../../../shared/session/staff_view.dart';
import '../../../../shared/theme/theme.dart';
import '../../../m54_crm_guests/presentation/past_visits_screen.dart';
import '../../../m57_loyalty/points/application/points_providers.dart';
import '../../../m57_loyalty/points/presentation/points_activity_row.dart';
import '../../../../shared/ui/button/igongo_button.dart';
import '../../../../shared/ui/card/igongo_card.dart';
import '../../../../shared/ui/toast/igongo_toast.dart';
import '../id_lookup/id_lookup_screen.dart';
import 'profile_action_group.dart';
import 'profile_action_row.dart';
import 'profile_banner.dart';
import 'profile_card.dart';
import 'profile_footer.dart';
import 'profile_row_tone.dart';
import 'profile_section_title.dart';
import 'profile_stats.dart';

/// Height of the red banner below the status bar, as in the design.
const _bannerBodyHeight = 190.0;

/// How far the profile card overlaps the bottom of the banner.
const _cardOverlap = 32.0;

/// The person's own profile and account actions.
class MyProfileScreen extends ConsumerWidget {
  /// Creates the profile for [screen].
  const MyProfileScreen(this.screen, {super.key});

  /// The screen's context.
  final ScreenContext screen;

  /// Asks, then signs out and returns to the sign-in screen.
  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    // Step 1: the confirmation shows the signed-in person's name and email.
    final session = ref.read(sessionProvider).valueOrNull;
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => SignOutDialog(name: session?.name ?? '', email: session?.email ?? ''),
    );
    if (yes != true) return;
    // Step 2: sign out, then leave the screen.
    await ref.read(sessionProvider.notifier).signOut();
    if (context.mounted) screen.open('S00-05');
  }

  /// Asks, then deletes the account; the server's refusal shows as a toast.
  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    // Step 1: the person must type DELETE; the dialog answers true only when confirmed.
    final yes = await showDialog<bool>(context: context, builder: (_) => const DeleteAccountDialog());
    if (yes != true) return;
    // Step 2: delete the account; a refusal from the server shows as a toast.
    try {
      await ref.read(sessionProvider.notifier).deleteMyAccount();
      if (context.mounted) screen.open('S00-05');
    } on ApiException catch (e) {
      // The server only deletes with a fresh sign-in: ask the person to sign in again.
      final message = e.code == 'SESSION_EXPIRED' ? 'For your safety, sign in again before deleting your account.' : e.message;
      if (context.mounted) showIgongoToast(context, message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).valueOrNull;
    // The super admin's switches: a loading or failed read keeps both actions shown (the server still checks).
    final actions = ref.watch(accountActionsProvider).valueOrNull ?? AccountActions.defaults;
    final prefs = PreferencesScope.of(context);
    final staffView = ref.watch(staffViewProvider);
    // Staff see the guest app here until they switch to the staff app with the tile below.
    final guest = showsGuestApp(session, staffView: staffView);
    // Step 1b: the points wallet, read here so the points row is left out entirely when it is not needed.
    final wallet = ref.watch(pointsWalletProvider).valueOrNull;
    // Step 1: the banner height includes the status bar, so the card overlaps the same spot as the design.
    final bannerHeight = MediaQuery.paddingOf(context).top + _bannerBodyHeight;
    final list = ScreenListView(
      children: [
        // Step 1a: the banner, with the card (or the sign-in prompt) overlapping its lower edge.
        Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ProfileBanner(
                height: bannerHeight,
                onToggleTheme: () {
                  // Light and dark swap; the red stays the same in both.
                  final dark = Theme.of(context).brightness == Brightness.dark;
                  prefs.themeMode = dark ? ThemeMode.light : ThemeMode.dark;
                },
                onTextSize: () => screen.open('S00-33'),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(IgongoSpace.lg, bannerHeight - _cardOverlap, IgongoSpace.lg, 0),
              child: session == null
                  ? _SignInPrompt(onSignIn: () => screen.open('S00-05'))
                  : Column(
                      spacing: IgongoSpace.md,
                      children: [
                        ProfileCard(
                          name: session.name,
                          email: session.email,
                          displayId: session.displayId,
                          isStaff: session.isStaff,
                          onEdit: () => screen.open('S54-05'),
                        ),
                        // The guest's three numbers (staff do not get the tiles).
                        if (guest) const ProfileStats(),
                      ],
                    ),
            ),
          ],
        ),
        // Step 2: the guest's activity: bookings, invoices and past visits.
        if (guest) ...[
          const ProfileSectionTitle('Resort Activity'),
          ProfileActionGroup(
            children: [
              // My points: left out while the programme is off or the wallet has not loaded, so no empty divider shows.
              if (wallet != null && wallet.enabled) PointsActivityRow(wallet: wallet, onTap: () => screen.open('S57-01')),
              // The bookings and orders list (the Bookings tab, S67-01).
              ProfileActionRow(
                title: 'My Bookings & Orders',
                subtitle: 'Stays, tables, tours and food orders',
                icon: Icons.event_available_outlined,
                tone: ProfileRowTone.solid,
                onTap: () => screen.open('S67-01'),
              ),
              ProfileActionRow(
                title: 'Folio & Digital Invoices',
                subtitle: 'UGX Billing & Statements',
                icon: Icons.receipt_long_outlined,
                onTap: () => screen.open('S78-06'),
              ),
              ProfileActionRow(
                title: 'Past Visits & Museum Tours',
                subtitle: 'Erijukiro Cultural Museum',
                icon: Icons.account_balance_outlined,
                onTap: () =>
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PastVisitsScreen())),
              ),
            ],
          ),
        ],
        // Step 3: the account actions, only when someone is signed in.
        if (session != null) ...[
          const ProfileSectionTitle('Account & Security'),
          ProfileActionGroup(
            children: [
              // Step 3-0: the super admin finds a person by their ID and gives them a role.
              if (session.isSuperAdmin)
                ProfileActionRow(
                  title: 'Find a Person by ID',
                  subtitle: 'Enter an ID to give a role',
                  icon: Icons.person_search_outlined,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const IdLookupScreen())),
                ),
              // Step 3a: staff with a staff role switch between the guest app and the staff app here.
              if (session.isStaff)
                ProfileActionRow(
                  title: staffView ? 'Switch to Guest App' : 'Switch to Staff App',
                  subtitle: staffView ? 'See the app as a guest' : 'Open your staff screens',
                  icon: Icons.swap_horiz,
                  tone: ProfileRowTone.solid,
                  onTap: () {
                    // Step 3b: flip the view, then open the home of the app now shown.
                    ref.read(staffViewProvider.notifier).state = !staffView;
                    screen.open('S00-21');
                  },
                ),
              // The devices signed in to the account (S00-36).
              ProfileActionRow(
                title: 'Signed-in Devices',
                subtitle: 'Phones and browsers signed in to your account',
                icon: Icons.smartphone_outlined,
                tone: ProfileRowTone.neutral,
                onTap: () => screen.open('S00-36'),
              ),
              if (actions.allowSignOut)
                ProfileActionRow(
                  title: 'Sign Out',
                  icon: Icons.logout,
                  tone: ProfileRowTone.neutral,
                  onTap: () => _signOut(context, ref),
                ),
              // Step 3a: staff can see the app as a guest does (the client view), as the staff base role says.
              if (session.isStaff)
                ProfileActionRow(
                  title: 'Switch to client view',
                  subtitle: 'See the app as a guest',
                  icon: Icons.swap_horiz,
                  tone: ProfileRowTone.neutral,
                  // Same switch as Switch to Guest App on this screen: flip to the guest app, then open its home.
                  onTap: () {
                    ref.read(staffViewProvider.notifier).state = false;
                    screen.open('S00-21');
                  },
                ),
              if (!session.isStaff && actions.allowSelfDelete)
                ProfileActionRow(
                  title: 'Delete Account',
                  icon: Icons.delete_outline,
                  tone: ProfileRowTone.danger,
                  chevron: false,
                  trailing: Text(
                    'Irreversible',
                    style: context.text.labelSmall?.copyWith(color: context.palette.error),
                  ),
                  onTap: () => _delete(context, ref),
                ),
            ],
          ),
        ],
        // Step 4: the heritage quote and the hotel line.
        const ProfileFooter(),
      ],
    );
    // Step 5: a guest's banner sits under the status bar, so its icons turn light (white on red).
    return guest ? AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light, child: list) : list;
  }
}

/// The card shown when nobody is signed in: a short line and the sign-in button.
class _SignInPrompt extends StatelessWidget {
  /// Creates the prompt.
  const _SignInPrompt({required this.onSignIn});

  /// Opens the sign-in screen.
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) => IgongoCard(
    padding: const EdgeInsets.all(IgongoSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: IgongoSpace.md,
      children: [
        Text('Sign in to see your bookings, orders and receipts.', style: context.text.bodyMedium),
        IgongoButton(label: 'Sign in or create an account', expand: true, onPressed: onSignIn),
      ],
    ),
  );
}
