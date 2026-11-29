// The guest content endpoints. The app reads the switched-on content (`/api/content`,
// public). The super admin reads the whole document (`/api/content/all`) and saves it
// (`PUT /api/content`), so the admin works on the raw JSON and keeps every list intact.

import '../../api/api_client.dart';
import '../domain/guest_content.dart';

/// Calls the content API.
class ContentApi {
  /// Creates the calls on [_api].
  const ContentApi(this._api);

  final ApiClient _api;

  /// The switched-on content the guest app shows.
  Future<GuestContent> content() async => GuestContent.fromJson(await _api.get('/api/content'));

  /// The whole document, every item and its switch, for the super admin.
  Future<Json> adminDocument() => _api.get('/api/content/all');

  /// Saves the whole [document] and returns what the server kept.
  Future<Json> saveDocument(Json document) => _api.put('/api/content', document);
}
