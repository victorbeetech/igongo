// The hotel's WhatsApp number as digits, read from the public settings (the super
// admin's Hotel profile > Whatsapp). Every WhatsApp button watches this one value:
// when it is empty (the admin has not set a number yet) the button hides or disables itself.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../hotel/application/public_settings_providers.dart';
import 'whatsapp_digits.dart';

/// The digits of the hotel's WhatsApp number, or "" while it is unset or the settings are still loading.
final hotelWhatsappDigitsProvider = Provider<String>((ref) {
  // Step 1: the public settings; no value yet (loading or unreachable) counts as unset.
  final typed = ref.watch(publicSettingsProvider).valueOrNull?.hotel.whatsapp ?? '';
  // Step 2: turn the typed number into digits with the country code.
  return whatsappDigits(typed);
});
