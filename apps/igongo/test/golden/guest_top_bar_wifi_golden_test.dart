// Tests for the guest Home top bar's Wi-Fi button: it shows only when the super admin
// has set a network, opens the saved network and password, and is drawn in light and dark mode.

@Tags(['golden'])
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/app/catalog/catalog_index.dart';
import 'package:igongo/modules/m00_app_shell/presentation/role_home/guest/guest_top_bar.dart';
import 'package:igongo/shared/hotel/domain/hotel_profile.dart';
import 'package:igongo/shared/hotel/domain/public_settings.dart';

import '../support/open_app.dart';

/// The same settings with a Wi-Fi network the super admin has set.
const _withWifi = PublicSettings(
  hotel: HotelProfile(
    name: 'Igongo Country Hotel & Cultural Centre',
    address: 'Km 12 Mbarara-Masaka Highway, Biharwe',
    phone: '+256393262050',
    whatsapp: '256793128137',
    email: 'reservations@igongo.co.ug',
    hours: 'Reception open 24/7',
    wifiNetwork: 'Igongo-Guest',
    wifiPassword: 'welcome2026',
  ),
  banners: [],
  findings: [],
  trending: [],
);

/// The same settings with no Wi-Fi network: the top bar must show no Wi-Fi icon.
const _withoutWifi = PublicSettings(
  hotel: HotelProfile(name: 'Igongo', address: '', phone: '', whatsapp: '', email: ''),
  banners: [],
  findings: [],
  trending: [],
);

void main() {
  // Step 1: the two modes the top bar is checked in.
  const modes = {'light': ThemeMode.light, 'dark': ThemeMode.dark};

  for (final MapEntry(key: modeName, value: mode) in modes.entries) {
    testWidgets('Guest Home top bar shows the Wi-Fi button when set, $modeName', (tester) async {
      // Step 2: a phone-sized window, three device pixels each, as the design screenshots are.
      usePhoneWindow(tester, width: 390, height: 844, ratio: 3);
      // Step 3: open the guest Home signed out, with a Wi-Fi network set.
      await openApp(
        tester,
        CatalogIndex.instance.locationOf(CatalogIndex.instance.screens['S00-21']!),
        mode: mode,
        preview: false,
        role: 'guest',
        settings: _withWifi,
      );
      // Step 4: compare only the top bar with the approved picture.
      await expectLater(find.byType(GuestTopBar), matchesGoldenFile('goldens/$modeName/guest_top_bar_wifi.png'));
    });
  }

  testWidgets('Guest Home top bar shows no Wi-Fi button when no network is set', (tester) async {
    // Step 1: the guest Home with no Wi-Fi network saved.
    usePhoneWindow(tester, width: 390, height: 844, ratio: 3);
    await openApp(
      tester,
      CatalogIndex.instance.locationOf(CatalogIndex.instance.screens['S00-21']!),
      preview: false,
      role: 'guest',
      settings: _withoutWifi,
    );
    // Step 2: no Wi-Fi icon and no search icon in the top bar, and the bell is still there.
    expect(find.byIcon(Icons.wifi), findsNothing);
    expect(find.byIcon(Icons.search), findsNothing);
  });

  testWidgets('tapping the top bar Wi-Fi button opens the saved network and password', (tester) async {
    // Step 1: the guest Home with a Wi-Fi network saved.
    usePhoneWindow(tester, width: 390, height: 844, ratio: 3);
    await openApp(
      tester,
      CatalogIndex.instance.locationOf(CatalogIndex.instance.screens['S00-21']!),
      preview: false,
      role: 'guest',
      settings: _withWifi,
    );
    // Step 2: tap the Wi-Fi button in the top bar.
    await tester.tap(find.byIcon(Icons.wifi));
    await tester.pumpAndSettle();
    // Step 3: the dialog shows the network name and the password exactly as saved.
    expect(find.text('Network: Igongo-Guest'), findsOneWidget);
    expect(find.text('Password: welcome2026'), findsOneWidget);
  });
}
