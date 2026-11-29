// Loads the hotel profile from the server's public settings. Every guest reads
// the same profile, so a Wi-Fi change the super admin saves shows up on the next
// load, with no app update.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session_controller.dart';
import 'hotel_profile.dart';

/// The hotel profile. Falls back to [HotelProfile.empty] when the server cannot be reached,
/// so the footer quietly hides the lines it has no value for.
final hotelProfileProvider = FutureProvider.autoDispose<HotelProfile>((ref) async {
  // Step 1: ask the public settings endpoint, which needs no sign-in.
  try {
    final settings = await ref.watch(apiClientProvider).get('/api/public/settings');
    // Step 2: read the hotel section; a missing section gives the empty profile.
    final hotel = settings['hotel'];
    if (hotel is! Map<String, dynamic>) return HotelProfile.empty;
    return HotelProfile.fromJson(hotel);
  } on Object {
    // Step 3: offline or server error: no details, no crash.
    return HotelProfile.empty;
  }
});
