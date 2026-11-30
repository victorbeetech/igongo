// The NFC scan calls, as typed methods: the tap lookup, clock at a station,
// meal claim, staff search and card assignment. Every call is the real API;
// nothing here returns sample data.

import '../api/api_client.dart';
import 'nfc_tap.dart';

/// A staff member found by search, for assigning a card.
class StaffPick {
  /// Creates a pick.
  const StaffPick({required this.staffId, required this.name, required this.staffNumber, this.department});

  /// Reads one staff item from the HR search reply.
  factory StaffPick.fromJson(Json json) => StaffPick(
    staffId: json['staffId'] as String,
    name: json['name'] as String,
    staffNumber: json['staffNumber'] as String,
    department: json['department'] as String?,
  );

  /// The staff record ID to give the card to.
  final String staffId;

  /// The person's name.
  final String name;

  /// The staff number, such as `IGG-0042`.
  final String staffNumber;

  /// The department, when set.
  final String? department;
}

/// Calls the NFC scan endpoints.
class NfcApi {
  /// Creates the calls on [_api].
  const NfcApi(this._api);

  final ApiClient _api;

  /// Looks up a chip UID or a typed card number. Exactly one of [uid] and [cardNumber] is given.
  Future<NfcTap> tap({String? uid, String? cardNumber}) async {
    final body = uid != null ? {'uid': uid} : {'cardNumber': cardNumber};
    return NfcTap.fromJson(await _api.post('/api/nfc/tap', body));
  }

  /// Clocks the card's holder in or out at [station]. Uses the chip UID when there is one, else the QR text.
  Future<Json> clock(NfcTap tap, {required String station}) =>
      _api.post('/api/attendance/station-clock', {..._identity(tap), 'station': station});

  /// Marks the holder as having eaten the meal being served now (the server picks it).
  Future<Json> serveMeal(NfcTap tap) => _api.post('/api/staff-meals/serve', _identity(tap));

  /// Finds active staff by number or name, for assigning a card.
  Future<List<StaffPick>> searchStaff(String text) async {
    final json = await _api.get('/api/hr/staff?q=${Uri.encodeQueryComponent(text)}');
    return [for (final i in json['items'] as List<dynamic>) StaffPick.fromJson(i as Json)];
  }

  /// A staff member's earnings statement (lifetime totals and payslips), for the salary mode.
  Future<Json> earningsFor(String staffId) => _api.get('/api/earnings/staff/$staffId');

  /// Registers a blank card for an unregistered chip UID, and returns its card ID.
  Future<String> registerChip(String uid) async {
    final json = await _api.post('/api/cards', {'uid': uid});
    return json['cardId'] as String;
  }

  /// Gives a card to a staff member (the server refuses when the card is already held).
  Future<void> issue(String cardId, String staffId) => _api.post('/api/cards/$cardId/issue', {'staffId': staffId});

  /// Returns a card to stock, so it can be given to someone else.
  Future<void> resetCard(String cardId) => _api.post('/api/cards/$cardId/reset');

  /// The identity the station and canteen calls take: the chip UID for a real tap, else the QR text.
  Map<String, Object> _identity(NfcTap tap) {
    final uid = tap.uid;
    if (uid != null) return {'uid': uid};
    return {'qr': tap.cardQr ?? ''};
  }
}
