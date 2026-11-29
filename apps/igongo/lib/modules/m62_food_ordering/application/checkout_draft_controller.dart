// Holds the guest's checkout choices while the checkout screens are open.
// Each step changes the draft here; the screens only read it. Pricing and
// placing the order go through the API, never worked out in the app.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/format/request_key.dart';
import '../domain/cart_line.dart';
import '../domain/cart_quote.dart';
import '../domain/checkout_draft.dart';
import '../domain/delivery_pin.dart';
import 'cart_controller.dart';
import 'orders_providers.dart';
import 'saved_pin_providers.dart';

/// Changes the checkout draft.
class CheckoutDraftController extends Notifier<CheckoutDraft> {
  @override
  CheckoutDraft build() => CheckoutDraft(requestKey: newRequestKey());

  /// Starts a new checkout with a new key (called when the guest opens checkout).
  void start() => state = CheckoutDraft(requestKey: newRequestKey());

  /// Chooses the order type [type]. Changing it clears the place, time, zone and price that belonged to the old type.
  void setType(String type, {String? lastZone, String lastPlace = ''}) {
    final s = state;
    // Delivery starts with last time's place (the guest still confirms it).
    final keepDelivery = type == 'delivery' && s.zone == null && s.place.isEmpty;
    state = CheckoutDraft(
      requestKey: s.requestKey,
      type: type,
      zone: keepDelivery ? lastZone : null,
      place: keepDelivery ? lastPlace : '',
      notes: s.notes,
      allergies: s.allergies,
      promo: s.promo,
      method: s.method,
      phone: s.phone,
    );
  }

  /// Chooses the delivery zone [zone]; the confirmation is asked again.
  void setZone(String zone) => state = CheckoutDraft(
    requestKey: state.requestKey,
    type: state.type,
    zone: zone,
    place: state.place,
    arriveAt: state.arriveAt,
    pin: state.pin,
    notes: state.notes,
    allergies: state.allergies,
    promo: state.promo,
    method: state.method,
    phone: state.phone,
  );

  /// Types the room, table or delivery place; a changed place needs confirming again.
  void setPlace(String place) => state = state.copyWith(place: place);

  /// Sets when the guest is coming, or null for as soon as possible.
  void setArriveAt(DateTime? at) => state = CheckoutDraft(
    requestKey: state.requestKey,
    type: state.type,
    zone: state.zone,
    place: state.place,
    arriveAt: at,
    pin: state.pin,
    confirmedFor: state.confirmedFor,
    notes: state.notes,
    allergies: state.allergies,
    promo: state.promo,
    method: state.method,
    phone: state.phone,
  );

  /// The guest ticks or unticks "confirm delivery to this place".
  void setConfirmed(bool confirmed) =>
      state = state.copyWith(confirmedFor: confirmed ? '${state.zone}|${state.place.trim()}' : '');

  /// Fills the zone and place from the guest's saved pin, and keeps its map point.
  void useSavedPin(DeliveryPin pin) => state = state.copyWith(zone: pin.zone, place: pin.label, pin: pin);

  /// Uses [pin] for this checkout straight away, then saves it on the server for the guest's next order.
  /// Returns false when the save failed (the order still uses the point).
  Future<bool> pin(DeliveryPin pin) async {
    state = state.copyWith(pin: pin);
    try {
      await ref.read(savedPinApiProvider).save(pin);
      ref.invalidate(savedPinProvider);
      return true;
    } on Exception {
      return false;
    }
  }

  /// Sets the kitchen note.
  void setNotes(String notes) => state = state.copyWith(notes: notes);

  /// Sets the allergies.
  void setAllergies(String allergies) => state = state.copyWith(allergies: allergies);

  /// Sets the promo or voucher code (the server checks it when priced).
  void setPromo(String promo) => state = state.copyWith(promo: promo);

  /// Chooses the pay method and, for mobile money, the phone that pays.
  void setPayment(String method, {String phone = ''}) => state = state.copyWith(method: method, phone: phone);

  /// Stores the server's latest price.
  void setQuote(CartQuote quote) => state = state.copyWith(quote: quote);

  /// The server's price for [outlet] and [lines] with this draft's code and delivery; stores it and returns it.
  Future<CartQuote> price(String outlet, List<CartLine> lines) async {
    final quote = await ref.read(ordersApiProvider).quote(state.toBody(outlet, lines));
    state = state.copyWith(quote: quote);
    return quote;
  }

  /// The cart's outlet, read here so screens need one import.
  String? get outlet => ref.read(cartProvider).outlet;
}

/// The checkout draft for the checkout screens.
final checkoutDraftProvider = NotifierProvider<CheckoutDraftController, CheckoutDraft>(CheckoutDraftController.new);
