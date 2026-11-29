// Tests the uploaded logo in the guest content: read when set, empty when not.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/content/domain/guest_content.dart';

void main() {
  // A logo the super admin uploaded is read as its address.
  test('reads the uploaded logo address', () {
    final content = GuestContent.fromJson({'logoUrl': 'https://api.example/api/files/fil_1'});
    expect(content.logoUrl, 'https://api.example/api/files/fil_1');
  });

  // Without an uploaded logo (or from an older API), the built-in logo shows.
  test('no logo means the built-in logo', () {
    expect(GuestContent.fromJson({}).logoUrl, isNull);
    expect(GuestContent.fromJson({'logoUrl': null}).logoUrl, isNull);
  });
}
