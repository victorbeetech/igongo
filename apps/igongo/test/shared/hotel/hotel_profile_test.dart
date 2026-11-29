// Tests the hotel profile the guest Home footer reads from the public settings:
// the Wi-Fi line shows only when the super admin has set a network.

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/hotel/hotel_profile.dart';

void main() {
  group('HotelProfile', () {
    test('reads the Wi-Fi network and password the super admin saved', () {
      // Step 1: a hotel section as the server returns it after the admin saves it.
      final profile = HotelProfile.fromJson({
        'address': 'Km 12 Mbarara-Masaka Highway, Biharwe',
        'phone': '+256393262050',
        'wifiNetwork': 'Igongo-Guest',
        'wifiPassword': 'welcome2026',
      });
      // Step 2: the values are read exactly, and the line shows.
      expect(profile.wifiNetwork, 'Igongo-Guest');
      expect(profile.wifiPassword, 'welcome2026');
      expect(profile.hasWifi, isTrue);
    });

    test('hides the Wi-Fi line when no network is set, even if spaces were typed', () {
      expect(HotelProfile.fromJson({'wifiNetwork': '', 'wifiPassword': ''}).hasWifi, isFalse);
      expect(HotelProfile.fromJson({'wifiNetwork': '   '}).hasWifi, isFalse);
      expect(HotelProfile.empty.hasWifi, isFalse);
    });

    test('treats missing or non-text fields as not set', () {
      final profile = HotelProfile.fromJson({'wifiNetwork': 42, 'phone': null});
      expect(profile.wifiNetwork, '');
      expect(profile.phone, '');
      expect(profile.hasWifi, isFalse);
    });
  });
}
