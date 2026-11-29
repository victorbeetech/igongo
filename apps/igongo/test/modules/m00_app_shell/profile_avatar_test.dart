// Tests for the Me avatar: the uploaded photo fills the red disc when there is one,
// and the initials show when there is no photo (none uploaded, or still loading).

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m00_app_shell/presentation/my_profile/profile_avatar.dart';
import 'package:igongo/shared/files/profile_photo_providers.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_component.dart';

/// A valid one-pixel PNG, so the photo really decodes in the test.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

/// Pumps the avatar for "Grace Guest" with [photo] as the uploaded photo (null for none).
Future<void> _pump(WidgetTester tester, {required Uint8List? photo, bool dark = false}) => pumpComponent(
  tester,
  ProviderScope(
    overrides: [currentProfilePhotoProvider.overrideWith((ref) async => photo)],
    child: const ProfileAvatar(name: 'Grace Guest'),
  ),
  dark: dark,
);

void main() {
  bothModes('shows the uploaded photo when there is one', (tester, dark) async {
    await _pump(tester, photo: _png, dark: dark);
    await tester.pumpAndSettle();
    // The photo is an image; the initials are not shown.
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('GG'), findsNothing);
  });

  bothModes('shows the initials when there is no photo', (tester, dark) async {
    await _pump(tester, photo: null, dark: dark);
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    expect(find.text('GG'), findsOneWidget);
  });
}
