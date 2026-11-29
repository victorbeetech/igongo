// The menu settings: the outlets and which of them take app orders (`/api/menu/settings`).
// Read by the staff editor; saved whole by the super admin (the server records the change).

import '../../../shared/api/api_client.dart';

/// Calls the menu settings endpoints.
class MenuSettingsApi {
  /// Creates the calls on [_api].
  const MenuSettingsApi(this._api);

  final ApiClient _api;

  /// The outlets and the keys of those that take app orders.
  Future<Json> read() => _api.get('/api/menu/settings');

  /// Saves [settings] (outlets and clientOutlets) in full.
  Future<Json> save(Json settings) => _api.put('/api/menu/settings', settings);
}
