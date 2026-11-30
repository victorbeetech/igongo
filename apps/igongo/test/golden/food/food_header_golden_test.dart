// Golden (screenshot) test for the unified Food header: one soft container with
// the app row, the search row and the Dine-in / Delivery / Takeaway switch. Made
// in light and dark mode. Regenerate with
// `flutter test --update-goldens --tags golden test/golden/food`.

@Tags(['golden'])
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/food_home/food_header_card.dart';
import 'package:igongo/shared/theme/igongo_theme.dart';

import '../../support/open_app.dart';

void main() {
  // Step 1: the two modes, each under the same brand theme.
  const modes = {'light': ThemeMode.light, 'dark': ThemeMode.dark};

  for (final MapEntry(key: modeName, value: mode) in modes.entries) {
    testWidgets('food header on a large phone, $modeName', (tester) async {
      // Step 2: a large phone window at two device pixels.
      usePhoneWindow(tester, width: 430, height: 932, ratio: 2);
      // Step 3: the header at the top of the screen, with Dine-in chosen.
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: IgongoTheme.light,
          darkTheme: IgongoTheme.dark,
          themeMode: mode,
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: FoodHeaderCard(
                venue: 'Kahwa Kanuzire Terrace',
                location: 'Mbarara, Uganda',
                onHistory: () {},
                onSearch: (_) {},
                onFilter: () {},
                orderType: 'dine_in',
                onOrderType: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Step 4: compare with the saved picture.
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$modeName/food_header.png'));
    });
  }
}
