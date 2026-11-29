// Golden (screenshot) tests for the guest Home footer: the address, the hours and
// Call Front Desk, in light and dark mode. The Wi-Fi button now lives in the top bar
// (see guest_top_bar_wifi_golden_test.dart). The footer is shown with the hotel details
// the design shows, so it can be compared with the design.

@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/app/catalog/catalog_index.dart';
import 'package:igongo/modules/m00_app_shell/presentation/role_home/guest/guest_contact_footer.dart';
import 'package:igongo/shared/hotel/domain/hotel_content_item.dart';
import 'package:igongo/shared/hotel/domain/hotel_profile.dart';
import 'package:igongo/shared/hotel/domain/public_settings.dart';
import 'package:material_ui/material_ui.dart';

import '../support/open_app.dart';

/// The hotel details the design's footer shows.
const _designSettings = PublicSettings(
  hotel: HotelProfile(
    name: 'Igongo Country Hotel & Cultural Centre',
    address: 'Km 12 Mbarara-Masaka Highway, Biharwe',
    phone: '+256393262050',
    whatsapp: '256000000002',
    email: 'reservations@igongo.co.ug',
    hours: 'Reception open 24/7',
  ),
  banners: [HotelContentItem(id: 'b1', title: 'Heritage Suite', subtitle: 'Two nights', imageFileId: '', screen: '')],
  findings: [],
  trending: [],
);

void main() {
  // Step 1: the two modes the footer is checked in.
  const modes = {'light': ThemeMode.light, 'dark': ThemeMode.dark};

  for (final MapEntry(key: modeName, value: mode) in modes.entries) {
    testWidgets('Guest Home footer with address and front desk, $modeName', (tester) async {
      // Step 2: a phone-sized window, three device pixels each, as the design screenshots are.
      usePhoneWindow(tester, width: 390, height: 844, ratio: 3);
      // Step 3: open the guest Home signed out, with the design's hotel details.
      await openApp(
        tester,
        CatalogIndex.instance.locationOf(CatalogIndex.instance.screens['S00-21']!),
        mode: mode,
        preview: false,
        role: 'guest',
        settings: _designSettings,
      );
      // Step 4: scroll the footer into view, then compare only the footer with the approved picture.
      final footer = find.byType(GuestContactFooter);
      // The Home list builds its rows lazily, so scroll it until the footer is on screen.
      await tester.scrollUntilVisible(footer, 300, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await expectLater(footer, matchesGoldenFile('goldens/$modeName/guest_footer.png'));
    });
  }
}
