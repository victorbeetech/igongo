// One staff meal served to one person today, as the canteen list shows it.

import '../../../shared/api/api_client.dart';

/// One served meal: who had it, which meal, how the card was read, and when.
class ServedMealClaim {
  /// Creates a served-meal row.
  const ServedMealClaim({
    required this.mealKey,
    required this.method,
    required this.at,
    required this.staffName,
    required this.staffNumber,
    required this.department,
  });

  /// Reads one row from the API's JSON. The staff record may be missing, so its fields may be null.
  factory ServedMealClaim.fromJson(Json json) {
    // The API sends the person as `staff`; it is null when the record has gone.
    final staff = json['staff'] as Json?;
    return ServedMealClaim(
      mealKey: '${json['mealKey']}',
      method: '${json['method']}',
      at: DateTime.parse('${json['at']}').toLocal(),
      staffName: staff?['name'] as String? ?? 'Unknown person',
      staffNumber: staff?['staffNumber'] as String? ?? '',
      department: staff?['department'] as String?,
    );
  }

  /// The meal's key, such as `lunch`.
  final String mealKey;

  /// How the person was served: nfc, qr or manual.
  final String method;

  /// When the meal was served, in local time.
  final DateTime at;

  /// The person's name, or a plain label when the record is gone.
  final String staffName;

  /// The number printed on the person's card, such as `IGG-0042`.
  final String staffNumber;

  /// The department key, or null when the person has none.
  final String? department;
}
