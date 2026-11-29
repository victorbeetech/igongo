// Golden (picture) tests for the services catalogue on Home and on Bookings.
// The services are fake, shaped like the API's JSON, so the pictures need no
// server. Prices are not set (0), as the admin leaves them until the hotel enters them.
// Regenerate with `flutter test --update-goldens --tags golden test/golden/services`.

@Tags(['golden'])
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/bookings/application/bookings_providers.dart';
import 'package:igongo/shared/home_content/application/home_content_provider.dart';
import 'package:igongo/shared/home_content/domain/home_content.dart';
import 'package:igongo/shared/session/session_controller.dart';
import 'package:igongo/shared/bookings/domain/offering.dart';
import 'package:igongo/shared/bookings/presentation/home/resort_experiences_grid.dart';
import 'package:igongo/shared/services/services_experiences.dart';
import 'package:igongo/shared/services/services_place.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/guest_session.dart';
import '../../support/open_app.dart';

/// One fake service from the API's JSON shape.
Offering _service(String id, String kind, String name, {String? description, Map<String, String> details = const {}}) =>
    Offering.fromJson({
      'id': id,
      'kind': kind,
      'name': name,
      'price': 0,
      'capacity': 0,
      'slots': const <String>[],
      'description': description,
      'onDate': null,
      'details': details,
    });

/// Nine fake services, one per kind the admin can add, as the catalogue lists them.
final _services = [
  _service('executive-room', 'nights', 'Executive Room', description: 'A quiet room with a view of the gardens.'),
  _service('chalet', 'nights', 'Chalet', description: 'A private chalet for families.'),
  _service(
    'erijukiro-museum',
    'slot',
    'Erijukiro Museum',
    description: 'Artifacts and the story of the hill.',
    details: {'hours': '10 AM to 6 PM'},
  ),
  _service('eclipse-hill', 'enquiry', 'Eclipse Hill', description: 'A guided hike to the old viewpoint.'),
  _service('heated-pool', 'slot', 'Heated Pool', description: 'Open till 9 PM.'),
  _service('spa-sauna', 'slot', 'Spa and Sauna', description: 'Treatments in the herbal sanctuary.'),
  _service('conferences', 'enquiry', 'Conferences', description: 'Rooms for meetings and events.'),
  _service('craft-village', 'stock', 'Craft Village', description: 'Hand-made gifts from local makers.'),
  _service('safari', 'enquiry', 'Safari', description: 'Game drives on request.'),
];

void main() {
  // The Home screen reads the same catalogue; each mode gets its own picture.
  for (final (modeName, mode) in [('light', ThemeMode.light), ('dark', ThemeMode.dark)]) {
    testWidgets('home shows the services from the catalogue, $modeName', (tester) async {
      await openApp(
        tester,
        '/home',
        mode: mode,
        preview: false,
        overrides: [
          // A signed-in guest, so Home shows the guest's services and not the staff tiles.
          sessionProvider.overrideWith(FakeGuestSession.new),
          // The quick actions are off, so Home shows the services (the admin's quick actions replace them when on).
          homeContentProvider.overrideWith(
            (ref) async => const HomeContent(
              storiesOn: true,
              stories: [],
              quickActionsOn: false,
              quickActions: [],
              restaurantOn: true,
              whatsappOn: true,
            ),
          ),
          offeringsProvider(servicesPlace).overrideWith((ref) async => _services),
        ],
      );
      await tester.pumpAndSettle();
      // Step 1: scroll the first service card into view, so the picture shows the services.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -420));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/services/$modeName/home_services.png'));
    });
  }

  // The Bookings tab's cards: the same list, in the same grid.
  for (final (modeName, mode) in [('light', ThemeMode.light), ('dark', ThemeMode.dark)]) {
    testWidgets('bookings cards from the catalogue, $modeName', (tester) async {
      tester.view.physicalSize = const Size(430 * 2, 2000 * 2);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: IgongoTheme.light,
            darkTheme: IgongoTheme.dark,
            themeMode: mode,
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [ResortExperiencesGrid(experiences: AsyncValue.data(experiencesOf(_services)))],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/services/$modeName/bookings_services.png'),
      );
    });
  }
}
