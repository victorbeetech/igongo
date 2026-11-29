// The payment the guest picked on the payment step: the method key from the
// Payments API and the phone number when the method asks for one.

/// The guest's payment choice from the payment step.
class PaymentChoice {
  /// Creates a choice for [method], with [phone] when the method needs one.
  const PaymentChoice({required this.method, this.phone});

  /// The method key, such as `mtn_momo`.
  final String method;

  /// The phone number the approval prompt goes to, or null for methods that do not need one.
  final String? phone;
}
