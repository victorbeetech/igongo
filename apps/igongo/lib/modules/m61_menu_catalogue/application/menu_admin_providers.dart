// Riverpod providers for the menu editor: the staff item list, and the save call.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/api/api_client.dart';
import '../../../shared/session/session_controller.dart';
import '../data/menu_admin_api.dart';

/// The menu admin API, on the app's API client.
final menuAdminApiProvider = Provider((ref) => MenuAdminApi(ref.watch(apiClientProvider)));

/// Every menu item for the staff editor. Reloads after sign-in changes.
final menuAdminItemsProvider = FutureProvider.autoDispose<List<Json>>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(menuAdminApiProvider).items();
});
