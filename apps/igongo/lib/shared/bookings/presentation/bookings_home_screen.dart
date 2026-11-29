// The Bookings home (the Bookings tab), laid out as the design: the title row,
// the banner, the WhatsApp card (or the next stay's card), the pill tabs, the
// Resort Experiences cards and the floating chat button. Everything comes from the
// API and the super admin's settings; nothing is sample data.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';

import '../../bookings/application/guest_invoice_count_provider.dart';
import '../../catalog/catalog.dart';
import '../../format/day_key.dart';
import '../../public_settings/application/public_settings_provider.dart';
import '../../theme/theme.dart';
import '../application/bookings_providers.dart';
import '../domain/booking.dart';
import '../domain/booking_place.dart';
import 'home/active_reservation_card.dart';
import 'home/book_on_whatsapp_card.dart';
import 'home/booking_segment_tabs.dart';
import 'home/bookings_hero.dart';
import 'home/bookings_home_header.dart';
import 'home/floating_concierge_button.dart';
import 'home/resort_experiences_grid.dart';

/// The Bookings home for [screen]; [rooms] is where the stays live in the API.
class BookingsHomeScreen extends ConsumerWidget {
  /// Creates the home; tiles and pills open their screens through `screen.open`.
  const BookingsHomeScreen(this.screen, this.rooms, {super.key});

  /// The screen's context, for opening the pills and buttons.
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

  /// How many stays are upcoming (not cancelled, from today on): the Active Stays count.
  static int upcomingCount(List<Booking> all, DateTime today) {
    final from = dayKey(today);
    return [for (final b in all) if (b.status != 'cancelled' && (b.date ?? '').compareTo(from) >= 0) b].length;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Step 1: read the live data. Each one may still be loading or failed; the screen shows that per part.
    final settings = ref.watch(publicSettingsProvider);
    final bookings = ref.watch(myBookingsProvider(rooms));
    final all = bookings.valueOrNull ?? const <Booking>[];
    final invoices = ref.watch(guestInvoiceCountProvider).valueOrNull;
    final s = settings.valueOrNull;
    final today = DateTime.now();
    final stay = nextStay(all, today);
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
                // Step 5: the pill tabs, with their live counts.
                Padding(
                  padding: const EdgeInsets.only(top: IgongoSpace.sm),
                  child: BookingSegmentTabs(
                    activeCount: bookings.hasValue ? upcomingCount(all, today) : null,
                    invoiceCount: invoices,
                    open: screen.open,
                  ),
                ),
                // Step 6: the Resort Experiences cards from the settings.
                Padding(
                  padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.lg, IgongoSpace.lg, 0),
                  child: ResortExperiencesGrid(experiences: settings.whenData((v) => v.experiences)),
                ),
              ],
            ),
          ),
          // Step 7: the floating chat button, just above the bottom of the page.
          const Positioned(right: IgongoSpace.lg, bottom: IgongoSpace.lg, child: FloatingConcierge()),
        ],
      ),
    );
  }

  /// Reloads the settings, the bookings and the invoice count (pull to refresh).
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(publicSettingsProvider);
    ref.invalidate(myBookingsProvider(rooms));
    ref.invalidate(guestInvoiceCountProvider);
  }
}
