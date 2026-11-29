// Starts a payment with the chosen method and waits until the provider says
// it succeeded or failed. The API re-checks with the provider on every
// look, so the app only asks again every few seconds, for up to two minutes.

import 'dart:async';

import '../data/payments_api.dart';
import '../domain/payment.dart';

/// How often the app asks the API for the payment while it is pending.
const Duration kPayPollEvery = Duration(seconds: 4);

/// How many times to ask before the app stops waiting (about two minutes).
const int kPayPollTries = 30;

/// Starts paying record [recordId] of [module] by [method] (with [phone] for mobile money),
/// then waits. Returns the final payment; still pending when the guest should check later.
Future<Payment> payAndWait(
  PaymentsApi api, {
  required String module,
  required String recordId,
  required String method,
  String? phone,
}) async {
  // Step 1: ask the API to start it with the provider.
  var payment = await api.pay(module: module, recordId: recordId, method: method, phone: phone);
  // Step 2: while it is pending, ask again every few seconds (stops once it is settled).
  for (var tries = 0; payment.pending && tries < kPayPollTries; tries++) {
    await Future<void>.delayed(kPayPollEvery);
    payment = await api.byId(payment.id);
  }
  return payment;
}
