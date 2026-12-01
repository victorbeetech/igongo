// What a tap does in each scan mode. Takes the tap the API found and the
// mode the person chose, calls the real endpoint, and turns the reply (or the
// API's refusal) into one [ScanOutcome] for the result card.

import '../api/api_exception.dart';
import 'nfc_api.dart';
import 'nfc_tap.dart';
import 'scan_mode.dart';
import 'scan_outcome.dart';

/// Runs [mode] for [tap] and returns what happened. [now] is the phone's clock, used when the server gives no time.
Future<ScanOutcome> performScan(ScanMode mode, NfcTap tap, NfcApi api, {required DateTime now}) async {
  // Step 1: a chip nobody registered, or a card with no holder, needs assigning before any mode can use it.
  if (tap.kind == NfcTapKind.unknown) {
    return ScanOutcome(tone: OutcomeTone.needsCard, title: 'Chip not registered', detail: 'Assign it to a person to use it.', tap: tap, at: now);
  }
  if (tap.isUnassignedCard) {
    return ScanOutcome(tone: OutcomeTone.needsCard, title: 'Card not assigned', detail: '${tap.cardNumber ?? 'This card'} has no holder yet.', tap: tap, at: now);
  }
  // Step 2: an event wristband is not a staff card, so only the lookup mode accepts it.
  if (tap.kind == NfcTapKind.wristband && mode != ScanMode.lookUp) {
    return ScanOutcome(tone: OutcomeTone.error, title: 'Event wristband', detail: 'Use a staff card for ${mode.label.toLowerCase()}.', tap: tap, at: now);
  }
  // Step 3: run the mode's action.
  return switch (mode) {
    ScanMode.lookUp => _lookUp(tap, now),
    ScanMode.meals => _meal(tap, api, now),
    ScanMode.attendance => _clock(tap, api, now),
    ScanMode.salary => _salary(tap, api, now),
    ScanMode.enrol => _enrolCheck(tap, now),
  };
}

/// Enrol mode on a card that already has a holder: say who holds it and stop there (moving needs Who holds this card).
ScanOutcome _enrolCheck(NfcTap tap, DateTime now) {
  // Step 1: a held card is left alone in batch enrolling, so nobody is moved by accident.
  if (tap.holderStaffId != null) {
    return ScanOutcome(
      tone: OutcomeTone.already,
      title: 'Already held by ${tap.holderName ?? 'someone'}',
      detail: '${tap.cardNumber ?? 'This card'} is enrolled. Move it in Who holds this card.',
      tap: tap,
      at: now,
    );
  }
  // Step 2: a card with no holder is handled by performScan's first steps, so this only guards the switch.
  return ScanOutcome(tone: OutcomeTone.needsCard, title: 'Card not assigned', detail: 'Assign it to a person to enrol it.', tap: tap, at: now);
}

/// Shows who holds the card (or the wristband's event).
ScanOutcome _lookUp(NfcTap tap, DateTime now) {
  if (tap.kind == NfcTapKind.wristband) {
    return ScanOutcome(
      tone: OutcomeTone.done,
      title: 'Wristband ${tap.bandNumber ?? ''}',
      detail: '${tap.eventName ?? 'No event'} · ${tap.bandStatus ?? ''}',
      tap: tap,
      at: now,
    );
  }
  return ScanOutcome(
    tone: OutcomeTone.done,
    title: tap.holderName ?? 'Card',
    detail: '${tap.holderNumber ?? ''} ${tap.holderLine ?? ''} · card ${tap.cardNumber ?? ''} ${tap.cardStatus ?? ''}'.trim(),
    tap: tap,
    at: now,
  );
}

/// Marks the holder as having eaten the meal being served now. A second tap for the same meal is refused by the server (409), shown as "already".
Future<ScanOutcome> _meal(NfcTap tap, NfcApi api, DateTime now) async {
  final name = tap.holderName ?? 'Staff';
  try {
    await api.serveMeal(tap);
    return ScanOutcome(tone: OutcomeTone.done, title: '$name ate', detail: 'Marked as eaten at ${_clockText(now)}', tap: tap, at: now);
  } on ApiException catch (e) {
    // 409 means this person has already had this meal today.
    final again = e.status == 409;
    return ScanOutcome(
      tone: again ? OutcomeTone.already : OutcomeTone.error,
      title: again ? '$name has already eaten' : 'Meal not marked',
      detail: e.message,
      tap: tap,
      at: now,
    );
  }
}

/// Clocks the holder in or out. The server decides which: the reply carries the event kind and its time.
Future<ScanOutcome> _clock(NfcTap tap, NfcApi api, DateTime now) async {
  final name = tap.holderName ?? 'Staff';
  try {
    final json = await api.clock(tap, station: 'Phone scan');
    final event = json['event'] as Map<String, dynamic>? ?? const {};
    final isIn = event['kind'] == 'in';
    final at = DateTime.tryParse(event['at'] as String? ?? '')?.toLocal() ?? now;
    return ScanOutcome(
      tone: OutcomeTone.done,
      title: '$name clocked ${isIn ? 'in' : 'out'}',
      detail: 'at ${_clockText(at)}${event['late'] == true ? ' · late' : ''}',
      tap: tap,
      at: now,
    );
  } on ApiException catch (e) {
    // 409 is the double-tap guard: the same card was just read.
    final again = e.status == 409;
    return ScanOutcome(
      tone: again ? OutcomeTone.already : OutcomeTone.error,
      title: again ? '$name just tapped' : 'Clock not recorded',
      detail: e.message,
      tap: tap,
      at: now,
    );
  }
}

/// Shows the holder's lifetime net pay and how many payslips there are. Read only: nothing is paid or changed here.
Future<ScanOutcome> _salary(NfcTap tap, NfcApi api, DateTime now) async {
  final name = tap.holderName ?? 'Staff';
  try {
    final json = await api.earningsFor(tap.holderStaffId ?? '');
    final lifetime = json['lifetime'] as Map<String, dynamic>? ?? const {};
    final slips = (json['payslips'] as List<dynamic>? ?? const []).length;
    final net = (lifetime['net'] as num? ?? 0).round();
    return ScanOutcome(tone: OutcomeTone.done, title: '$name · ${_money(net)}', detail: 'Lifetime net pay · $slips payslip${slips == 1 ? '' : 's'}', tap: tap, at: now);
  } on ApiException catch (e) {
    return ScanOutcome(tone: OutcomeTone.error, title: 'Pay not shown', detail: e.message, tap: tap, at: now);
  }
}

/// "UGX 1,250,000" for an amount in shillings.
String _money(int amount) => 'UGX ${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',')}';

/// "08:05" for a time, using the phone's clock.
String _clockText(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
