// What one tap found, as the API's `POST /api/nfc/tap` reports it: a hotel
// card (with its holder, if any), an event wristband, or a chip nobody has
// registered. Parsed once here so every scan mode reads the same fields.

import '../api/api_client.dart';

/// The kinds of thing a tap can find.
enum NfcTapKind {
  /// A hotel card, whether or not someone holds it.
  staffCard,

  /// An event wristband.
  wristband,

  /// A chip (or typed number) the hotel has not registered.
  unknown;

  /// Reads the API's kind word. Anything unexpected counts as unknown.
  static NfcTapKind parse(String? word) => switch (word) {
    'staff-card' => NfcTapKind.staffCard,
    'wristband' => NfcTapKind.wristband,
    _ => NfcTapKind.unknown,
  };
}

/// One tap's result. Fields that do not apply to the kind are null.
class NfcTap {
  /// Creates a tap result.
  const NfcTap({
    required this.kind,
    this.uid,
    this.cardId,
    this.cardNumber,
    this.cardStatus,
    this.cardQr,
    this.holderStaffId,
    this.holderName,
    this.holderNumber,
    this.holderLine,
    this.bandNumber,
    this.bandStatus,
    this.eventName,
  });

  /// Reads the API reply (`kind`, `uid`, `card`, `holder`, `band`).
  factory NfcTap.fromJson(Json json) {
    final card = json['card'] as Json?;
    final holder = json['holder'] as Json?;
    final band = json['band'] as Json?;
    return NfcTap(
      kind: NfcTapKind.parse(json['kind'] as String?),
      uid: json['uid'] as String?,
      cardId: card?['cardId'] as String?,
      cardNumber: card?['cardNumber'] as String?,
      cardStatus: card?['status'] as String?,
      cardQr: card?['qr'] as String?,
      holderStaffId: holder?['staffId'] as String?,
      holderName: holder?['name'] as String?,
      holderNumber: holder?['staffNumber'] as String?,
      holderLine: _line(holder),
      bandNumber: band?['bandNumber'] as int?,
      bandStatus: band?['status'] as String?,
      eventName: band?['eventName'] as String?,
    );
  }

  /// What the tap found.
  final NfcTapKind kind;

  /// The chip UID, when the phone read one (null for a typed card number).
  final String? uid;

  /// The card's ID, for assigning or reissuing it.
  final String? cardId;

  /// The printed card number, such as `C-00001`.
  final String? cardNumber;

  /// The card's status word, such as `active` or `lost`.
  final String? cardStatus;

  /// The card's QR text, used when a tap has no chip UID.
  final String? cardQr;

  /// The holder's staff record ID, or null when nobody holds the card.
  final String? holderStaffId;

  /// The holder's name.
  final String? holderName;

  /// The holder's staff number, such as `IGG-0042`.
  final String? holderNumber;

  /// The holder's department and job title, for the result card.
  final String? holderLine;

  /// The wristband's number.
  final int? bandNumber;

  /// The wristband's status word.
  final String? bandStatus;

  /// The event the wristband is assigned to.
  final String? eventName;

  /// True when a hotel card with no holder came up (the "not assigned" case).
  bool get isUnassignedCard => kind == NfcTapKind.staffCard && holderStaffId == null;

  /// The holder's "department · job title" line, or null when either is missing.
  static String? _line(Json? holder) {
    if (holder == null) return null;
    final parts = [holder['department'], holder['jobTitle']].whereType<String>().where((s) => s.isNotEmpty);
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
