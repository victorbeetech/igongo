// The staff menu endpoints the super admin's menu editor uses (`/api/menu`).
// Everything the menu holds is read with `all=1`, including switched-off items.
// Items are never deleted: "remove" switches the item off, so old orders keep its name.

import '../../../shared/api/api_client.dart';

/// Calls the menu admin endpoints.
class MenuAdminApi {
  /// Creates the calls on [_api].
  const MenuAdminApi(this._api);

  final ApiClient _api;

  /// Every menu item, switched off or not, for the staff editor.
  Future<List<Json>> items() async {
    final json = await _api.get('/api/menu/items?all=1');
    return [for (final i in json['items'] as List<dynamic>) i as Json];
  }

  /// Adds a new item (POST) or changes an existing one (PATCH) with [item]'s fields.
  Future<Json> save(Json item, {required bool isNew}) => isNew
      ? _api.post('/api/menu/items', item)
      : _api.send('PATCH', '/api/menu/items/${item['id']}', item);
}
