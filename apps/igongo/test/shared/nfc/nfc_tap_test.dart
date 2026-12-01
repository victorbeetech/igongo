// Reads the tap reply the API sends, for each kind of chip.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/nfc/nfc_tap.dart';

void main() {
  test('a held card carries its holder and line', () {
    final tap = NfcTap.fromJson({
      'kind': 'staff-card',
      'uid': '04A1B2C3D4E5F6',
      'card': {'cardId': 'c1', 'cardNumber': 'C-00001', 'status': 'active', 'qr': 'IGG-CARD:x'},
      'holder': {'staffId': 's1', 'name': 'Sam', 'staffNumber': 'IGG-0001', 'department': 'kitchen', 'jobTitle': 'Cook'},
    });
    expect(tap.kind, NfcTapKind.staffCard);
    expect(tap.isUnassignedCard, isFalse);
    expect(tap.holderName, 'Sam');
    expect(tap.holderLine, 'kitchen · Cook');
  });

  test('a card with no holder is unassigned', () {
    final tap = NfcTap.fromJson({
      'kind': 'staff-card',
      'uid': null,
      'card': {'cardId': 'c2', 'cardNumber': 'C-00002', 'status': 'in_stock', 'qr': 'IGG-CARD:y'},
      'holder': null,
    });
    expect(tap.isUnassignedCard, isTrue);
    expect(tap.holderLine, isNull);
  });

  test('a wristband and an unknown chip parse, and a made-up kind counts as unknown', () {
    final band = NfcTap.fromJson({
      'kind': 'wristband',
      'uid': '04F0',
      'band': {'bandNumber': 2, 'status': 'assigned', 'eventKey': 'gala', 'eventName': 'Gala'},
    });
    expect(band.kind, NfcTapKind.wristband);
    expect(band.bandNumber, 2);
    expect(band.eventName, 'Gala');
    expect(NfcTap.fromJson({'kind': 'unknown', 'uid': '04AA'}).kind, NfcTapKind.unknown);
    expect(NfcTap.fromJson({'kind': 'something-new'}).kind, NfcTapKind.unknown);
  });
}
