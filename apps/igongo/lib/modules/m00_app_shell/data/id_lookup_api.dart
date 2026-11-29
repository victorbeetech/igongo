// The three calls the ID lookup screen makes: find a person by ID, list the
// roles that can be given, and give a role. All go through the signed-in API client.

import '../../../shared/api/api_client.dart';
import '../domain/found_person.dart';
import '../domain/role_option.dart';

/// Finds the one account with [displayId] (6 to 10 digits). Throws [ApiException] when none has it.
Future<FoundPerson> findPersonById(ApiClient api, String displayId) async {
  // Step 1: ask the API for the account with this ID.
  final json = await api.get('/api/users/by-number/$displayId');
  // Step 2: read the summary into the app's model.
  return FoundPerson.fromJson(json);
}

/// The roles that can be given, in the order the API lists them.
Future<List<RoleOption>> listRoles(ApiClient api) async {
  // Step 1: the API returns the roles under `items`.
  final json = await api.get('/api/access/roles');
  final items = json['items'] as List<dynamic>? ?? const <dynamic>[];
  // Step 2: read each role.
  return [for (final item in items) RoleOption.fromJson(item as Map<String, dynamic>)];
}

/// Gives the role [roleId] to the account [userId]. A staff role makes the account staff.
Future<void> giveRole(ApiClient api, String userId, String roleId) async {
  await api.post('/api/access/users/$userId/roles', {'roleId': roleId});
}
