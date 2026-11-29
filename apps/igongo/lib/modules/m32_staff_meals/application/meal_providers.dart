// Staff Meals' live data for the app's screens (Riverpod).

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/session/session_controller.dart';
import '../data/meals_api.dart';
import '../domain/meal_rule.dart';
import '../domain/my_meal.dart';
import '../domain/served_day.dart';

/// The Staff Meals API on the app's client.
final mealsApiProvider = Provider((ref) => MealsApi(ref.watch(apiClientProvider)));

/// My meals today; reloads when the session changes.
final myMealsProvider = FutureProvider.autoDispose<List<MyMeal>>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(mealsApiProvider).today();
});

/// The meal names and hours; reloads when the session changes.
final mealRulesProvider = FutureProvider.autoDispose<List<MealRule>>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(mealsApiProvider).rules();
});

/// Today's served list in my scope (counts and who had each meal); reloads when the session changes.
final servedTodayProvider = FutureProvider.autoDispose<ServedDay>((ref) {
  ref.watch(sessionProvider);
  return ref.watch(mealsApiProvider).served();
});
