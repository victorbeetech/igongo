// The number of invoices the guest has, for the E-Receipts pill on the Bookings
// tab. It reads the guest's own records from the documents API (the server returns
// only the signed-in guest's records to a guest).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../session/session_controller.dart';

/// How many invoices the guest has; the pill shows no count while this is loading or failed.
final guestInvoiceCountProvider = FutureProvider.autoDispose<int>((ref) async {
  // Step 1: watch the session so a sign-in or sign-out reloads the count.
  ref.watch(sessionProvider);
  // Step 2: ask for the guest's invoices and count them.
  final json = await ref.watch(apiClientProvider).get('/api/documents/records?type=invoice');
  return (json['items'] as List<dynamic>? ?? const <dynamic>[]).length;
});
