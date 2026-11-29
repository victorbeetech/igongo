// Guest details before a stay is booked (design: "Guest Details", primary guest
// version). Shows the reserved room, its dates and rooms, the arrival time and
// the guest's special wishes. The arrival time and wishes are sent with the
// booking as its notes, since the API has no fields for them. The price and
// deposit come from the room API, and the booking then moves on to payment.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo_tokens/igongo_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/checkout_app_bar.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/checkout_flow/checkout_section_card.dart';
import 'package:igongo/shared/bookings/application/bookings_providers.dart';
import 'package:igongo/shared/bookings/domain/booking_place.dart';
import 'package:igongo/shared/bookings/domain/booking_selection.dart';
import 'package:igongo/shared/bookings/domain/offering.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_bottom_bar.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_price_row.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_section_heading.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_select_chip.dart';
import 'package:igongo/shared/bookings/presentation/flow/common/flow_submit.dart';
import 'package:igongo/shared/format/day_label.dart';
import 'package:igongo/shared/format/ugx.dart';
import 'package:igongo/shared/theme/theme.dart';

/// The arrival times a guest can pick, in the order the screen shows them.
const _arrivals = ['12:00 PM', '2:00 PM', '4:00 PM', '6:00 PM'];

/// The guest details step of a stay: the reserved room, the arrival time and the wishes.
class CottageGuestDetailsScreen extends ConsumerStatefulWidget {
  /// Creates the step for [room] (with [units] rooms) over [dates] at [place].
  const CottageGuestDetailsScreen({
    super.key,
    required this.place,
    required this.room,
    required this.units,
    required this.dates,
  });

  /// The room booking module.
  final BookingPlace place;

  /// The room type reserved.
  final Offering room;

  /// How many rooms.
  final int units;

  /// The check-in and check-out days.
  final BookingSelection dates;

  @override
  ConsumerState<CottageGuestDetailsScreen> createState() => _CottageGuestDetailsScreenState();
}

class _CottageGuestDetailsScreenState extends ConsumerState<CottageGuestDetailsScreen> {
  /// The arrival time picked (index into [_arrivals]).
  int _arrival = 1;

  /// The special wishes the guest typed (dietary, celebration, room wishes).
  final _wishes = TextEditingController();

  /// True while the booking is being made.
  bool _busy = false;

  @override
  void dispose() {
    _wishes.dispose();
    super.dispose();
  }

  /// The notes sent with the booking: the arrival time, then the guest's wishes.
  String get _notes {
    final wishes = _wishes.text.trim();
    return ['Arrival: ${_arrivals[_arrival]}', if (wishes.isNotEmpty) 'Wishes: $wishes'].join('. ');
  }

  /// Books the stay with the notes, then moves on (pay now, pay on arrival or the receipt).
  Future<void> _confirm() async {
    setState(() => _busy = true);
    await submitFlowBooking(
      context,
      ref,
      widget.place,
      lines: [(offering: widget.room, units: widget.units)],
      date: widget.dates.fromKey,
      endDate: widget.dates.toKey,
      notes: _notes,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final rules = ref.watch(bookingRulesProvider(widget.place)).valueOrNull;
    final nights = widget.dates.nights;
    // Step 1: the price is the room's nightly price times the rooms and nights; the API prices the booking.
    final total = widget.room.price * widget.units * nights;
    final deposit = rules?.depositOn(total) ?? 0;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: const CheckoutAppBar(title: 'Guest Details'),
      bottomNavigationBar: FlowBottomBar(
        caption: deposit > 0 ? 'Deposit due today' : 'Total stay value',
        amount: ugx(deposit > 0 ? deposit : total),
        buttonLabel: 'Confirm Stay',
        icon: Icons.hotel_outlined,
        onPressed: _busy ? null : _confirm,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(IgongoSpace.lg, IgongoSpace.md, IgongoSpace.lg, IgongoSpace.xxl),
        children: [
          // Step 2: the reserved room and its days, from the choice on the previous screen.
          CheckoutSectionCard(
            padding: const EdgeInsets.all(IgongoSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.room.name, style: context.text.titleMedium?.copyWith(fontFamily: IgongoFonts.brand, color: palette.primary)),
                const SizedBox(height: IgongoSpace.xs),
                Text(
                  '${shortDay(widget.dates.from)} to ${shortDay(widget.dates.to ?? widget.dates.from)} · $nights ${nights == 1 ? 'night' : 'nights'} · ${widget.units} ${widget.units == 1 ? 'room' : 'rooms'}',
                  style: context.text.bodySmall?.copyWith(color: palette.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: IgongoSpace.lg),
          // Step 3: the arrival time.
          const FlowSectionHeading(eyebrow: 'Arrival', title: 'Estimated Arrival Time'),
          const SizedBox(height: IgongoSpace.md),
          Wrap(
            spacing: IgongoSpace.sm,
            runSpacing: IgongoSpace.sm,
            children: [
              for (var i = 0; i < _arrivals.length; i++)
                FlowSelectChip(label: _arrivals[i], selected: _arrival == i, onTap: () => setState(() => _arrival = i)),
            ],
          ),
          const SizedBox(height: IgongoSpace.lg),
          // Step 4: the guest's wishes, sent with the booking.
          const FlowSectionHeading(eyebrow: 'Wishes', title: 'Special Wishes'),
          const SizedBox(height: IgongoSpace.md),
          TextField(
            controller: _wishes,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Dietary, celebration or room wishes',
              hintText: 'For example vegetarian preference, fresh juice on arrival, extra pillows',
              filled: true,
              fillColor: palette.surface,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(IgongoRadius.md)),
            ),
          ),
          const SizedBox(height: IgongoSpace.lg),
          // Step 5: the amounts, from the API.
          CheckoutSectionCard(
            padding: const EdgeInsets.all(IgongoSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FlowPriceRow(label: '${widget.room.name} x ${widget.units}, $nights nights', amount: ugx(total)),
                FlowPriceRow(label: 'Total stay value', amount: ugx(total), total: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
