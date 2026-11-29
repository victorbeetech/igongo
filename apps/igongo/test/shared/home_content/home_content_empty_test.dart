// Tests the guest home with no server content: nothing demo shows, and the WhatsApp button stays.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/home_content/domain/home_content.dart';

void main() {
  // With no home section from the server, the home shows no stories or quick actions.
  test('no home section gives no demo tiles or stories', () {
    final home = HomeContent.fromJson(null);
    expect(home.showStories, isFalse);
    expect(home.showQuickActions, isFalse);
    expect(home.restaurantOn, isFalse);
  });

  // The WhatsApp support button stays on when the home cannot be read.
  test('the WhatsApp button stays on when the server gives nothing', () {
    expect(HomeContent.empty.whatsappOn, isTrue);
  });

  // A quick-action block that is missing shows no demo actions.
  test('a missing quick-action block shows none', () {
    final home = HomeContent.fromJson({'restaurant': {'enabled': true}});
    expect(home.quickActions, isEmpty);
    expect(home.showQuickActions, isFalse);
  });
}
