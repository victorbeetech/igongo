// One day's opening times of a restaurant, as the API sends them (`HH:MM`, hotel time).

/// The open and close times of one day.
class DayHours {
  /// Creates the times for one day.
  const DayHours({required this.open, required this.close});

  /// Reads one day from the API's JSON (`{open, close}`), or null for a closed day.
  static DayHours? fromJsonOrNull(Object? value) {
    // Step 1: a null day is a closed day.
    if (value is! Map) return null;
    // Step 2: read the two times.
    return DayHours(open: '${value['open']}', close: '${value['close']}');
  }

  /// The time the venue opens, as `HH:MM`.
  final String open;

  /// The time the venue closes, as `HH:MM`.
  final String close;
}
