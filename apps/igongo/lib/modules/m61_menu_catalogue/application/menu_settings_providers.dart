// Riverpod providers for the menu settings: which outlets exist and which take app orders.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/api/api_client.dart';
import '../../../shared/session/session_controller.dart';
import '../data/menu_settings_api.dart';

/// The menu settings API, on the app's API client.
final menuSettingsApiProvider = Provider((ref) => MenuSettingsApi(ref.watch(apiClientProvider)));

/// The menu settings for the staff screens. Reloads after sign-in changes.
final menuSettingsProvider = FutureProvider.autoDispose<Json>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(menuSettingsApiProvider).read();
});
