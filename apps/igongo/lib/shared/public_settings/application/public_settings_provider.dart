// Loads the public settings once per visit to the Bookings tab (Riverpod). The
// screen shows its own loading, error and empty states from this provider.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../session/session_controller.dart';
import '../domain/public_settings.dart';

/// The public settings from the API; reloads when the session changes.
final publicSettingsProvider = FutureProvider.autoDispose<PublicSettings>((ref) async {
  // Step 1: watch the session so a sign-in or sign-out reloads the settings.
  ref.watch(sessionProvider);
  // Step 2: read the public settings and parse them.
  final json = await ref.watch(apiClientProvider).get('/api/public/settings');
  return PublicSettings.fromJson(json);
});
