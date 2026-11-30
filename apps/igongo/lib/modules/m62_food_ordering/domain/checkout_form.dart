// The guest's checkout choices, as they are made across the checkout steps:
// how and when (order type and time), where (the delivery place and room, or the
// room or table typed), the payment choice, the kitchen notes and allergies,
// the promo code and whether points are spent. The steps fill it in, and the
// review step places the order from it. One value, one file.

import 'delivery_choice.dart';
import 'payment_choice.dart';

/// The guest's checkout choices so far. Every field starts empty.
class CheckoutForm {
  /// Creates a form; an empty form is the start of a checkout.
  const CheckoutForm({
    this.type,
    this.arriveAt,
    this.place = '',
    this.room = '',
    this.delivery,
    this.payment,
    this.paymentLabel,
    this.notes = '',
    this.allergies = '',
    this.promoCode = '',
    this.usePoints = false,
  });

  /// The order type the guest chose (delivery, room service, dine-in, takeaway or pre-order), or null.
  final String? type;

  /// When the guest is coming, or null for as soon as possible.
  final DateTime? arriveAt;

  /// The room (room service) or table (dine-in) the guest typed.
  final String place;

  /// The optional room number for a delivery.
  final String room;

  /// The delivery place the guest chose on the location step, or null.
  final DeliveryChoice? delivery;

  /// The payment method the guest chose on the payment step, or null.
  final PaymentChoice? payment;

  /// The payment method's display name, such as "MTN Mobile Money".
  final String? paymentLabel;

  /// Kitchen notes the guest typed.
  final String notes;

  /// Allergies the guest typed.
  final String allergies;

  /// The promo or voucher code the guest typed.
  final String promoCode;

  /// Whether the guest spends points on this order.
  final bool usePoints;

  /// A copy with the given fields replaced; the others keep their value.
  CheckoutForm copyWith({
    String? type,
    DateTime? arriveAt,
    String? place,
    String? room,
    DeliveryChoice? delivery,
    PaymentChoice? payment,
    String? paymentLabel,
    String? notes,
    String? allergies,
    String? promoCode,
    bool? usePoints,
  }) => CheckoutForm(
    type: type ?? this.type,
    arriveAt: arriveAt ?? this.arriveAt,
    place: place ?? this.place,
    room: room ?? this.room,
    delivery: delivery ?? this.delivery,
    payment: payment ?? this.payment,
    paymentLabel: paymentLabel ?? this.paymentLabel,
    notes: notes ?? this.notes,
    allergies: allergies ?? this.allergies,
    promoCode: promoCode ?? this.promoCode,
    usePoints: usePoints ?? this.usePoints,
  );
}
