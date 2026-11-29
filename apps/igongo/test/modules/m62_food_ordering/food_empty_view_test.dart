// Tests for the Food tab's empty design, shown when no outlet takes app orders yet.
// A fake API answers with an empty outlet list, so the screen must show the template
// layout with no sample dishes or prices, in light, dark and large-text modes.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/food_home/empty/food_empty_view.dart';
import 'package:igongo/modules/m62_food_ordering/presentation/food_home/empty/food_template_dish_card.dart';
import 'package:igongo/shared/api/api_client.dart';
import 'package:igongo/shared/preferences/text_size.dart';
import 'package:igongo/shared/session/session_controller.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/open_app.dart';

/// A fake API whose outlet list is empty, so the Food tab shows its empty design.
ApiClient _emptyOutletsApi() => ApiClient(
  baseUrl: 'https://api.test',
  token: () => 'test-token',
  client: MockClient((request) async {
    // Step 1: the outlet list answers with no outlets; any other path is a 404 so a stray call fails loudly.
    if (request.url.path == '/api/menu/outlets') {
      return http.Response(jsonEncode({'items': <Object>[]}), 200, headers: {'content-type': 'application/json'});
    }
    return http.Response('not found', 404);
  }),
);

void main() {
  testWidgets('with no outlets the Food tab shows the template design and the waiting note', (tester) async {
    usePhoneWindow(tester);
    await openApp(
      tester,
      '/food-ordering/food-home',
      preview: false,
      overrides: [apiClientProvider.overrideWithValue(_emptyOutletsApi())],
    );
    // The empty design is on screen: the template cards, the venue note and the menu note.
    expect(find.byType(FoodEmptyView), findsOneWidget);
    expect(find.byType(FoodTemplateDishCard), findsNWidgets(kTemplateDishCount));
    expect(find.textContaining('No outlet takes app orders yet'), findsOneWidget);
    // The menu note sits below the fold of the list, so scroll to it before checking.
    await tester.scrollUntilVisible(
      find.textContaining('The menu is empty for now'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('The menu is empty for now'), findsOneWidget);
    // No sample dish or price is shown.
    expect(find.textContaining('UGX'), findsNothing);
  });

  testWidgets('the empty Food design builds in dark mode without errors', (tester) async {
    usePhoneWindow(tester);
    await openApp(
      tester,
      '/food-ordering/food-home',
      mode: ThemeMode.dark,
      preview: false,
      overrides: [apiClientProvider.overrideWithValue(_emptyOutletsApi())],
    );
    expect(find.byType(FoodEmptyView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the empty Food design still fits at large text size', (tester) async {
    usePhoneWindow(tester);
    await openApp(
      tester,
      '/food-ordering/food-home',
      size: TextSize.large,
      preview: false,
      overrides: [apiClientProvider.overrideWithValue(_emptyOutletsApi())],
    );
    expect(find.byType(FoodEmptyView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
