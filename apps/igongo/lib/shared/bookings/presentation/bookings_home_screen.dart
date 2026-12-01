// The Bookings home (the Bookings tab), laid out as the design: the title row,
// the banner, the WhatsApp card (or the next stay's card), the Resort Experiences
// cards and the floating chat button. The receipts, bookings and calendar are
// opened from the title row's buttons, so there is no tab row between them. Everything comes from the
// API and the super admin's settings; nothing is sample data.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../catalog/catalog.dart';
import '../../format/day_key.dart';
import '../../public_settings/application/public_settings_provider.dart';
import '../../services/services_experiences.dart';
import '../../services/services_navigation.dart';
import '../../services/services_place.dart';
import '../../theme/theme.dart';
import '../application/bookings_providers.dart';
import '../domain/booking.dart';
import '../domain/booking_place.dart';
import 'home/active_reservation_card.dart';
import 'home/book_on_whatsapp_card.dart';
import 'home/bookings_hero.dart';
import 'home/bookings_home_header.dart';
import 'home/floating_concierge_button.dart';
import 'home/resort_experiences_grid.dart';

/// The Bookings home for [screen]; [rooms] is where the stays live in the API.
class BookingsHomeScreen extends ConsumerWidget {
  /// Creates the home; tiles and buttons open their screens through `screen.open`.
  const BookingsHomeScreen(this.screen, this.rooms, {super.key});

  /// The screen's context, for opening the tiles and buttons.
  final ScreenContext screen;

  /// The room booking place (the next stay and the bookings list come from it).
  final BookingPlace rooms;

  /// The number of the My bookings screen.
  static const _myBookingsId = 'S67-06';

  /// The number of the My receipts screen.
  static const _receiptsId = 'S78-06';

  /// The booking calendar (module 85), opened from the calendar badge.
  static const _calendarId = 'S85-01';

  /// The food ordering screen (used for Room Order).
  static const _foodId = 'S62-01';

  /// The guest's next stay: the soonest booking from today on that is not cancelled.
  static Booking? nextStay(List<Booking> all, DateTime today) {
    final from = dayKey(today);
    final upcoming = [
      for (final b in all)
        if (b.status != 'cancelled' && (b.date ?? '').compareTo(from) >= 0) b,
    ]..sort((a, b) => (a.date ?? '').compareTo(b.date ?? ''));
    return upcoming.firstOrNull;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: read the live data. Each one may still be loading or failed; the screen shows that per part.
    final settings = ref.watch(publicSettingsProvider);
    // The services catalogue: the cards on this tab come from the same list as Home.
    final services = ref.watch(offeringsProvider(servicesPlace));
    final all = ref.watch(myBookingsProvider(rooms)).valueOrNull ?? const <Booking>[];
    final s = settings.valueOrNull;
    final stay = nextStay(all, DateTime.now());
    return ColoredBox(
      // The page colour: the warm cream page (a dark page in dark mode).
      color: context.palette.warmCream,
      child: Stack(
        children: [
          // Step 2: the scrolling page, which can be pulled down to reload.
          RefreshIndicator(
            onRefresh: () => _refresh(ref),
            child: ListView(
              padding: const EdgeInsets.only(bottom: IgongoSpace.xxl),
              children: [
                BookingsHomeHeader(
                  onCalendar: () => screen.open(_calendarId),
                  onReceipts: () => screen.open(_receiptsId),
                  onHistory: () => screen.open(_myBookingsId),
                ),
                // Step 3: the banner; its words come from the settings.
                BookingsHero(
                  place: s?.address ?? '',
                  title: s?.bannerTitle ?? '',
                  subtitle: s?.bannerSubtitle ?? '',
                  tag: s?.bannerTag ?? '',
                ),
                // Step 4: the WhatsApp call to action, or the next stay's card when there is one.
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: IgongoSpace.lg, vertical: IgongoSpace.sm),
                  child: stay == null
                      ? const BookOnWhatsappCard()
                      : ActiveReservationCard(
                          stay: stay,
                          // The next stay comes from the room module, so it is a room.
                          isRoomStay: true,
                          onDigitalKey: () => screen.open(_myBookingsId),
                          onRoomOrder: () => screen.open(_foodId),
                          onManage: () => screen.open(_myBookingsId),
                          onEventDetails: () => screen.open(_myBookingsId),
                          onVenue: () => screen.open(_myBookingsId),
                        ),
                ),
                // Step 5: the Resort Experiences cards: one per service in the services catalogue. Each opens the services list.
                Padding(
                  padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.lg, IgongoSpace.lg, 0),
                  child: ResortExperiencesGrid(
                    experiences: services.whenData(experiencesOf),
                    onOpen: () => openServiceList(context, screen),
                  ),
                ),
              ],
            ),
          ),
          // Step 6: the floating chat button, just above the bottom of the page.
          const Positioned(right: IgongoSpace.lg, bottom: IgongoSpace.lg, child: FloatingConcierge()),
        ],
      ),
    );
  }

  /// Reloads the settings and the bookings (pull to refresh).
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(publicSettingsProvider);
    ref.invalidate(myBookingsProvider(rooms));
  }
}
