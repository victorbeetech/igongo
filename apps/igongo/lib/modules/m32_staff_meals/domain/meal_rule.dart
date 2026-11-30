// One staff meal's rules as the API gives them: its key, name and serving hours.
// Used by the Meals today screen to turn a meal key (such as `lunch`) into a name.

import '../../../shared/api/api_client.dart';

/// A staff meal and when it is served.
class MealRule {
  /// Creates a meal rule.
  const MealRule({required this.key, required this.name, required this.startsAt, required this.endsAt});

  /// Reads one meal rule from the API's JSON.
  factory MealRule.fromJson(Json json) => MealRule(
    key: '${json['key']}',
    name: '${json['name']}',
    startsAt: '${json['startsAt']}',
    endsAt: '${json['endsAt']}',
  );

  /// The meal's key, such as `lunch`. Claims refer to a meal by this key.
  final String key;

  /// The meal's name for people, such as `Lunch`.
  final String name;

  /// When serving starts, `HH:MM` hotel time.
  final String startsAt;

  /// When serving ends, `HH:MM` hotel time.
  final String endsAt;
}
