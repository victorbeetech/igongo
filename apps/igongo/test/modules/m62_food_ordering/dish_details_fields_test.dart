// Checks the dish details the menu now sends: a higher "was" price shows struck
// through with the percent off, the serves badge shows when set, and nothing
// extra shows when the menu has not set them.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/modules/m62_food_ordering/domain/menu_item.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/dish/dish_overview_card.dart';
import 'package:igongo/shared/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

/// A dish with the given detail fields; the rest is the minimum the card needs.
MenuItem _dish({int price = 24000, int? compareAtPrice, int? serves}) => MenuItem(
  id: 'd1',
  section: 'Grill',
  name: 'Beef platter',
  price: price,
  available: true,
  options: const [],
  allergens: const [],
  compareAtPrice: compareAtPrice,
  serves: serves,
);

/// Shows the overview card for [item] at a phone width inside the app theme.
Widget _page(MenuItem item) => MaterialApp(
  theme: IgongoTheme.light,
  home: Scaffold(
    body: SizedBox(width: 360, child: DishOverviewCard(item: item)),
  ),
);

void main() {
  testWidgets('a higher was price shows struck through with the percent off', (tester) async {
    await tester.pumpWidget(_page(_dish(compareAtPrice: 28000)));
    expect(find.text('UGX 28,000'), findsOneWidget);
    expect(find.text('-14% OFF'), findsOneWidget);
  });

  testWidgets('no was price, or one that is not higher, shows no discount', (tester) async {
    await tester.pumpWidget(_page(_dish()));
    expect(find.textContaining('OFF'), findsNothing);
    await tester.pumpWidget(_page(_dish(compareAtPrice: 20000)));
    expect(find.textContaining('OFF'), findsNothing);
  });

  testWidgets('serves shows when the menu sets it', (tester) async {
    await tester.pumpWidget(_page(_dish(serves: 2)));
    expect(find.text('Serves 2'), findsOneWidget);
  });

  testWidgets('serves is hidden when the menu has not set it', (tester) async {
    await tester.pumpWidget(_page(_dish()));
    expect(find.textContaining('Serves'), findsNothing);
  });
}
