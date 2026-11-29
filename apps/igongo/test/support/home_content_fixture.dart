// The guest home's content for the tests: the five quick actions the home shows
// on the super admin's own setup, so the designed screens and store pictures stay the same.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:igongo/shared/home_content/application/home_content_provider.dart';
import 'package:igongo/shared/home_content/domain/home_content.dart';
import 'package:igongo/shared/home_content/domain/home_quick_action.dart';

/// The home content every test uses: five quick actions, no stories, dish row and WhatsApp on.
const testHomeContent = HomeContent(
  storiesOn: true,
  stories: [],
  quickActionsOn: true,
  quickActions: [
    HomeQuickAction(title: 'Book stay', subtitle: 'Rooms and huts', icon: 'hotel', screenId: 'S67-01'),
    HomeQuickAction(title: 'Dine in', subtitle: 'Reserve table', icon: 'restaurant', screenId: 'S62-01'),
    HomeQuickAction(title: 'Museum', subtitle: 'Cultural tour', icon: 'museum', screenId: 'S68-01'),
    HomeQuickAction(title: 'Spa', subtitle: 'Massage and steam', icon: 'spa', screenId: 'S72-01'),
    HomeQuickAction(title: 'Pool', subtitle: 'Swim and relax', icon: 'pool', screenId: 'S71-01'),
  ],
  restaurantOn: true,
  whatsappOn: true,
);

/// Overrides the guest home's content with [testHomeContent], so no test calls the API for it.
Override homeContentFixture([HomeContent home = testHomeContent]) => homeContentProvider.overrideWith((ref) async => home);
