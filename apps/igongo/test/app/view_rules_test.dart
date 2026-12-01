// Which role a signed-in person's home is built from: a staff account with no
// role keys from the server still gets the base staff role, so its home shows
// the base tiles; a guest account with no role keys gets the guest role.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/app/router/view_rules.dart';
import 'package:igongo/shared/preferences/preferences.dart';
import 'package:igongo/shared/session/session.dart';

/// A signed-in person with the given staff flag and role keys.
Session _person({required bool isStaff, required List<String> roleKeys}) => Session(
  token: 'test-token',
  userId: 'acc_test',
  name: 'Test Person',
  isStaff: isStaff,
  permissions: const [],
  roleKeys: roleKeys,
);

void main() {
  // Preview off, so the person's own role decides the home.
  final prefs = AppPreferences()..previewMode = false;

  test('a staff account with no role keys gets the base staff role', () {
    final role = ViewRules.role(prefs, _person(isStaff: true, roleKeys: const []));
    expect(role.key, 'staff-base');
    expect(role.tiles, isNotEmpty);
  });

  test('a guest account with no role keys gets the guest role', () {
    final role = ViewRules.role(prefs, _person(isStaff: false, roleKeys: const []));
    expect(role.key, 'guest');
  });

  test('a staff account with a specific role keeps that role over the base', () {
    final role = ViewRules.role(prefs, _person(isStaff: true, roleKeys: const ['staff-base', 'receptionist']));
    expect(role.key, 'receptionist');
  });

  test('a staff account whose only known role is the guest role still gets a staff role, never the guest menu', () {
    final role = ViewRules.role(prefs, _person(isStaff: true, roleKeys: const ['guest']));
    expect(role.key, 'staff-base');
    expect(role.isClient, isFalse);
  });

  test('a staff member in the guest app gets the guest role, and in the staff app the staff role', () {
    final staff = _person(isStaff: true, roleKeys: const ['staff-base', 'receptionist']);
    expect(ViewRules.role(prefs, staff, staffView: false).key, 'guest');
    expect(ViewRules.role(prefs, staff, staffView: true).key, 'receptionist');
    // Switching back and forth gives the right role each time.
    expect(ViewRules.role(prefs, staff, staffView: false).isClient, isTrue);
    expect(ViewRules.role(prefs, staff, staffView: true).isClient, isFalse);
  });
}
