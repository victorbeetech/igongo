// The Staff Meals endpoints (`/api/staff-meals`) the app uses, as typed calls.

import '../../../shared/api/api_client.dart';
import '../domain/meal_rule.dart';
import '../domain/my_meal.dart';
import '../domain/served_day.dart';

/// Calls the Staff Meals API.
class MealsApi {
  /// Creates the calls on [_api].
  const MealsApi(this._api);

  /// The app's HTTP client.
  final ApiClient _api;

  /// Today's meals for me (S32-01).
  Future<List<MyMeal>> today() async {
    final json = await _api.get('/api/staff-meals/today');
    return [for (final m in json['meals'] as List<dynamic>) MyMeal.fromJson(m as Json)];
  }

  /// The meal list with its names and hours (S32-06), used to name the meals in the served list.
  Future<List<MealRule>> rules() async {
    final json = await _api.get('/api/staff-meals/rules');
    return [for (final m in json['meals'] as List<dynamic>) MealRule.fromJson(m as Json)];
  }

  /// Who was served on [date] (S32-04), or today when [date] is null; only my scope is returned.
  Future<ServedDay> served({String? date}) async {
    final json = await _api.get(date == null ? '/api/staff-meals/served' : '/api/staff-meals/served?date=$date');
    return ServedDay.fromJson(json);
  }
}
