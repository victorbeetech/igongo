// Checks the dish description: a short text shows no link, a long one is cut to
// three lines with "...more", and the link opens the full text, then folds it back.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/dish/dish_description.dart';
import 'package:igongo/shared/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A long description that runs past three lines at a phone width.
const _long =
    'Locally sourced prime Ankole beef skewers, slow-roasted over natural charcoal embers, infused with fresh garden rosemary and wild garlic. Served with sweet caramelized grilled plantains and zesty hand-diced heirloom kachumbari for an authentic royal culinary experience.';

/// Builds the description at a 320 pixel width inside the app theme.
Widget _page(String text) => MaterialApp(
  theme: IgongoTheme.light,
  home: Scaffold(
    body: SizedBox(width: 320, child: DishDescription(text: text)),
  ),
);

void main() {
  testWidgets('a short description shows no more link', (tester) async {
    await tester.pumpWidget(_page('Short and sweet.'));
    expect(find.text('...more'), findsNothing);
  });

  testWidgets('a long description shows more, and the link opens and folds the text', (tester) async {
    await tester.pumpWidget(_page(_long));
    expect(find.text('...more'), findsOneWidget);
    await tester.tap(find.text('...more'));
    await tester.pump();
    expect(find.text('less'), findsOneWidget);
    await tester.tap(find.text('less'));
    await tester.pump();
    expect(find.text('...more'), findsOneWidget);
  });
}
