// The company WhatsApp number guests chat with. The super admin sets it in the
// web admin (Business settings > Hotel profile > Whatsapp); the app reads it from
// the public settings. There is no number built into the app: until the super
// admin sets one, every WhatsApp button is hidden or disabled.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_client.dart';
import '../session/session_controller.dart';

/// Turns a typed number into digits with the country code: "0793 128 137" becomes 256793128137.
/// Anything that is not a digit is dropped, so "+256 793-128-137" also works.
String whatsappDigits(String typed) {
  // Step 1: keep only the digits.
  final digits = typed.replaceAll(RegExp(r'[^0-9]'), '');
  // Step 2: a local number starting with 0 gets Uganda's country code (256) in place of the 0.
  return digits.startsWith('0') ? '256${digits.substring(1)}' : digits;
}

/// The number as people read it: "256772123456" becomes "+256 772 123 456" (Uganda's 12-digit form),
/// and any other length is shown with a plus sign only.
String whatsappDisplay(String digits) {
  // Step 1: the Uganda form has 12 digits starting 256; group it as 3, 3, 3, 3.
  if (digits.length == 12 && digits.startsWith('256')) {
    return '+256 ${digits.substring(3, 6)} ${digits.substring(6, 9)} ${digits.substring(9)}';
  }
  // Step 2: any other number is shown as it was stored, with the plus sign.
  return '+$digits';
}

/// The number to chat with, from the super admin's settings. Null when the number is
/// not set yet, or when the server cannot be reached (the buttons then stay hidden or disabled).
final whatsappNumberProvider = FutureProvider.autoDispose<String?>((ref) async {
  try {
    // Step 1: read the public settings from the API (the same call the sign-in screen uses).
    final settings = await ref.watch(apiClientProvider).get('/api/public/settings');
    // Step 2: take the hotel's WhatsApp value, if the server sent one.
    final typed = (settings['hotel'] as Json?)?['whatsapp'] as String?;
    // Step 3: turn it into digits; an empty result means no number is set.
    final digits = whatsappDigits(typed ?? '');
    return digits.isEmpty ? null : digits;
  } on Object {
    // Step 4: the server could not be reached, so there is no number to use.
    return null;
  }
});
