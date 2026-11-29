// The canteen's day: how many had each meal, and the list of everyone served.

import '../../../shared/api/api_client.dart';
import 'served_meal_claim.dart';

/// The served list for one hotel day.
class ServedDay {
  /// Creates the day.
  const ServedDay({required this.date, required this.counts, required this.items});

  /// Reads the day from the API's JSON (`counts` is meal key to number served).
  factory ServedDay.fromJson(Json json) => ServedDay(
    date: '${json['date']}',
    counts: {for (final e in (json['counts'] as Json).entries) e.key: (e.value as num).toInt()},
    items: [for (final i in json['items'] as List<dynamic>) ServedMealClaim.fromJson(i as Json)],
  );

  /// The hotel day, `YYYY-MM-DD`.
  final String date;

  /// How many were served of each meal, keyed by meal key.
  final Map<String, int> counts;

  /// Every served claim in my scope, newest first.
  final List<ServedMealClaim> items;
}
