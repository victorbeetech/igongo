// Tests the guest Wi-Fi fields on the hotel profile: the top bar's Wi-Fi button
// shows only when the super admin has set a network.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/hotel/domain/hotel_profile.dart';

void main() {
  group('HotelProfile Wi-Fi', () {
    test('reads the Wi-Fi network and password the super admin saved', () {
      // Step 1: a hotel block as the server returns it after the admin saves it.
      final profile = HotelProfile.fromJson({'wifiNetwork': 'Igongo-Guest', 'wifiPassword': 'welcome2026'});
      // Step 2: the values are read exactly, and the line shows.
      expect(profile.wifiNetwork, 'Igongo-Guest');
      expect(profile.wifiPassword, 'welcome2026');
      expect(profile.hasWifi, isTrue);
    });

    test('hides the Wi-Fi line when no network is set, even if spaces were typed', () {
      expect(HotelProfile.fromJson({'wifiNetwork': '', 'wifiPassword': ''}).hasWifi, isFalse);
      expect(HotelProfile.fromJson({'wifiNetwork': '   '}).hasWifi, isFalse);
      expect(HotelProfile.fromJson(const {}).hasWifi, isFalse);
    });

    test('treats a missing password as an open network', () {
      final profile = HotelProfile.fromJson({'wifiNetwork': 'Igongo-Guest'});
      expect(profile.wifiPassword, '');
      expect(profile.hasWifi, isTrue);
    });
  });
}
