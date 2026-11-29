// Room choice for a stay (design: "Guest Details", room cards version), live
// from the room API. The rooms are the module's stay offerings with their real
// nightly prices. The guest picks the check-in and check-out days with the
// shared date picker and how many rooms. "Reserve Room" books the stay with
// those dates, then the guest pays now or on arrival on the shared screens.
// The "Included" grid is the hotel's standard copy from the design.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/checkout_app_bar.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/checkout_section_card.dart';
import 'package:igongo/shared/bookings/application/bookings_providers.dart';
import 'package:igongo/shared/bookings/domain/booking_place.dart';
import 'package:igongo/shared/bookings/domain/booking_selection.dart';
import 'package:igongo/shared/bookings/domain/offering.dart';
import 'package:igongo/shared/bookings/presentation/date_select_screen.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_bottom_bar.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_choice_tile.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_hero.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_offerings_scope.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_price_row.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_section_heading.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_submit.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_tag.dart';
import 'package:igongo/shared/format/day_label.dart';
import 'package:igongo/shared/format/ugx.dart';
import 'package:igongo/shared/theme/theme.dart';

/// The hotel's standard "Included" copy from the design, as (icon, title, detail).
const List<(IconData, String, String)> _included = [
  (Icons.restaurant_outlined, 'Organic buffet', 'Fresh Ankole breakfast'),
  (Icons.wifi, 'High-speed Wi-Fi', 'Cottage-wide fibre'),
  (Icons.pool_outlined, 'Swimming pool', 'Complimentary access'),
];

/// The stay room-choice screen, live from the room API.
class StayRoomGuestDetailsScreen extends ConsumerStatefulWidget {
  /// Creates the room-choice screen for [place] (the room module).
  const StayRoomGuestDetailsScreen({super.key, required this.place});

  /// The room booking module.
  final BookingPlace place;

  @override
  ConsumerState<StayRoomGuestDetailsScreen> createState() => _StayRoomGuestDetailsScreenState();
}

class _StayRoomGuestDetailsScreenState extends ConsumerState<StayRoomGuestDetailsScreen> {
  /// The picked room type (index into the stay offerings).
  int _room = 0;

  /// How many rooms of that type.
  int _units = 1;

  /// The check-in and check-out days, or null until the guest picks them.
  BookingSelection? _dates;

  /// True while the booking is being made.
  bool _busy = false;

  /// Opens the shared date picker (check-in and check-out) and keeps the days picked.
  Future<void> _pickDates() async {
    final picked = await Navigator.of(context).push<BookingSelection>(
      MaterialPageRoute<BookingSelection>(builder: (_) => DateSelectScreen(nights: true, initial: _dates)),
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  /// Books the room type on the days picked, then moves on (pay now, pay on arrival or the receipt).
  Future<void> _reserve(Offering room, BookingSelection dates) async {
    setState(() => _busy = true);
    await submitFlowBooking(
      context,
      ref,
      widget.place,
      lines: [(offering: room, units: _units)],
      date: dates.fromKey,
      endDate: dates.toKey,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Step 1: the stay offerings are the room types; they are priced per night.
    final all = ref.watch(offeringsProvider(widget.place)).valueOrNull ?? const <Offering>[];
    final rooms = [for (final o in all) if (o.kind == 'nights') o];
    final rules = ref.watch(bookingRulesProvider(widget.place)).valueOrNull;
    final room = rooms.isEmpty ? null : rooms[_room.clamp(0, rooms.length - 1)];
    final dates = _dates;
    final nights = dates?.nights ?? 0;
    // Step 2: the price is the room's nightly price times the rooms and nights; the API prices the booking.
    final total = room == null || nights < 1 ? 0 : room.price * _units * nights;
    final deposit = rules?.depositOn(total) ?? 0;
    final canReserve = room != null && nights >= 1 && !_busy;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Guest Details'),
      bottomNavigationBar: room == null
          ? null
          : FlowBottomBar(
              caption: deposit > 0 ? 'Deposit due today' : 'Total stay value',
              amount: ugx(deposit > 0 ? deposit : total),
              buttonLabel: 'Reserve Room',
              icon: Icons.hotel_outlined,
              onPressed: canReserve && dates != null ? () => _reserve(room, dates) : null,
            ),
      body: FlowOfferingsScope(
        place: widget.place,
        emptyText: 'No rooms are on sale yet.',
        builder: (context, _, _) => rooms.isEmpty || room == null
            ? const Center(child: Text('No rooms are on sale yet.'))
            : _body(rooms, room, dates, nights, total),
      ),
    );
  }

  /// The screen body, once the rooms load.
  Widget _body(List<Offering> rooms, Offering room, BookingSelection? dates, int nights, int total) {
    final palette = context.palette;
    final from = rooms.map((r) => r.price).reduce((a, b) => a < b ? a : b);
    return ListView(
      padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, 0, IgongoSpace.lg, IgongoSpace.xxl),
      children: [
        // Hero: the hotel's stay copy, with the lowest nightly price from the API.
        FlowHero(
          photo: 'assets/photos/hotel-cottages.jpg',
          kicker: 'Igongo signature stays',
          title: 'Royal Thatched Cottages & Suites',
          detail: 'From ${ugx(from)} a night',
          badge: const FlowTag('Heritage sanctuary', solid: true),
          height: 200,
        ),
        const SizedBox(height: IgongoSpace.lg),
        // Step 3: the stay: the days picked, or a prompt to pick them.
        CheckoutSectionCard(
          padding: const EdgeInsets.all(IgongoSpace.lg),
          child: dates == null
              ? _PickDatesPrompt(onTap: _pickDates)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('Stay duration', style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                        FlowTag('$nights ${nights == 1 ? 'night' : 'nights'}'),
                      ],
                    ),
                    const SizedBox(height: IgongoSpace.sm),
                    Row(
                      children: [
                        Expanded(child: _DateBlock(label: 'Check-in', date: dates.from)),
                        const SizedBox(width: IgongoSpace.sm),
                        Expanded(child: _DateBlock(label: 'Check-out', date: dates.to ?? dates.from)),
                      ],
                    ),
                    const SizedBox(height: IgongoSpace.sm),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton(onPressed: _pickDates, child: const Text('Change dates')),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: IgongoSpace.lg),
        // Step 4: the room types, each with its nightly price from the API.
        const FlowSectionHeading(eyebrow: 'Select sanctuary room', title: 'Select Sanctuary Room'),
        const SizedBox(height: IgongoSpace.md),
        for (var i = 0; i < rooms.length; i++) ...[
          FlowChoiceTile(
            title: rooms[i].name,
            subtitle: rooms[i].description,
            amount: '${ugx(rooms[i].price)} / night',
            selected: room.id == rooms[i].id,
            onTap: () => setState(() {
              _room = i;
              _units = 1;
            }),
          ),
          const SizedBox(height: IgongoSpace.sm),
        ],
        // Step 5: how many rooms of this type.
        Row(
          children: [
            Expanded(child: Text('How many rooms', style: context.text.titleSmall)),
            IconButton(
              tooltip: 'Fewer rooms',
              icon: const Icon(Icons.remove),
              onPressed: _units > 1 ? () => setState(() => _units--) : null,
            ),
            Text('$_units', style: context.text.titleMedium),
            IconButton(
              tooltip: 'More rooms',
              icon: const Icon(Icons.add),
              onPressed: _units < room.capacity ? () => setState(() => _units++) : null,
            ),
          ],
        ),
        const SizedBox(height: IgongoSpace.md),
        // Step 6: what the stay includes (the hotel's standard copy).
        const FlowSectionHeading(eyebrow: 'Included', title: 'Included With Your Stay'),
        const SizedBox(height: IgongoSpace.md),
        for (final (icon, title, detail) in _included)
          CheckoutSectionCard(
            padding: const EdgeInsets.all(IgongoSpace.sm),
            child: Row(
              children: [
                Icon(icon, color: palette.primary, size: 20),
                const SizedBox(width: IgongoSpace.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                      Text(detail, style: context.text.labelSmall?.copyWith(color: palette.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: IgongoSpace.md),
        // Step 7: the reservation summary, once the days are picked.
        if (dates != null && nights >= 1)
          CheckoutSectionCard(
            padding: const EdgeInsets.all(IgongoSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Reservation Summary', style: context.text.titleMedium?.copyWith(fontFamily: IgongoFonts.brand)),
                const SizedBox(height: IgongoSpace.sm),
                FlowPriceRow(label: '${room.name} x $_units, $nights nights', amount: ugx(total)),
                FlowPriceRow(label: 'Total stay value', amount: ugx(total), total: true),
              ],
            ),
          ),
      ],
    );
  }
}

/// The card shown until the guest picks the stay days: tapping it opens the date picker.
class _PickDatesPrompt extends StatelessWidget {
  /// Creates the prompt.
  const _PickDatesPrompt({required this.onTap});

  /// Opens the date picker.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(Icons.calendar_month_outlined, color: palette.primary),
          const SizedBox(width: IgongoSpace.sm),
          Expanded(child: Text('Pick check-in and check-out', style: context.text.titleSmall)),
          Icon(Icons.chevron_right, color: palette.textMuted),
        ],
      ),
    );
  }
}

/// One stay date: its label and the day, in words.
class _DateBlock extends StatelessWidget {
  /// Creates the block.
  const _DateBlock({required this.label, required this.date});

  /// The small heading, such as "Check-in".
  final String label;

  /// The day shown.
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.labelMedium?.copyWith(color: palette.textMuted)),
        Text(shortDay(date), style: context.text.titleSmall),
      ],
    );
  }
}
