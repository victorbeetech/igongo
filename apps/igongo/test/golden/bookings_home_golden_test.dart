// Golden test for the Bookings & Services screen's layout: the title row, the
// banner, the WhatsApp card, the pill tabs and the Resort Experiences cards, in
// light and dark mode at a small (360) and a large (430) phone width. The cards
// use fixed test values here (test data only; the app itself reads the API).
// Compare the picture with the design before merging.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/bookings/domain/resort_experience.dart';
import 'package:igongo/shared/bookings/presentation/home/book_on_whatsapp_card.dart';
import 'package:igongo/shared/bookings/presentation/home/booking_segment_tabs.dart';
import 'package:igongo/shared/bookings/presentation/home/bookings_home_header.dart';
import 'package:igongo/shared/bookings/presentation/home/bookings_hero.dart';
import 'package:igongo/shared/bookings/presentation/home/resort_experiences_grid.dart';
import 'package:igongo/shared/theme/theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // Step 1: the test cards, one per kind, in the order the design shows them.
  const cards = [
    ResortExperience(
      title: 'Accommodations',
      subtitle: 'Chalets & executive rooms',
      badge: 'Chalet Stay',
      priceLabel: 'From',
      priceText: 'UGX 180K',
      icon: 'stay',
    ),
    ResortExperience(
      title: 'Dining & Bars',
      subtitle: 'Kaahwa Kanuzire terrace',
      badge: 'Dine-in / Room',
      priceLabel: 'Menu',
      priceText: 'Table Booking',
      icon: 'dining',
    ),
    ResortExperience(
      title: 'Museum Tour',
      subtitle: 'Eriijukiro artifacts & lore',
      badge: '10 AM – 6 PM',
      priceLabel: 'Entry',
      priceText: 'UGX 15,000',
      icon: 'museum',
    ),
    ResortExperience(
      title: 'Eclipse Hike',
      subtitle: '1520 AD Biharwe hill',
      badge: 'Scenic Hike',
      priceLabel: 'Guide',
      priceText: 'Reserve',
      icon: 'hike',
    ),
  ];

  // Step 2: each phone width in each mode gets its own picture.
  for (final width in [360.0, 430.0]) {
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      final name = mode == ThemeMode.light ? 'light' : 'dark';
      testWidgets('bookings home at ${width.toInt()} wide, $name mode', (tester) async {
        tester.view.physicalSize = Size(width * 2, 2400 * 2);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: IgongoTheme.light,
              darkTheme: IgongoTheme.dark,
              themeMode: mode,
              home: Scaffold(
                // Step 3: the page in the same order as the screen: title, banner, WhatsApp card, pills, cards.
                body: ListView(
                  children: [
                    BookingsHomeHeader(onCalendar: () {}, onReceipts: () {}, onHistory: () {}),
                    const BookingsHero(
                      place: 'Mbarara, Uganda',
                      title: 'Experience the Regal Spirit of Ankole',
                      subtitle: 'Centuries of royalty, cuisine, and timeless Western Uganda hospitality.',
                      tag: 'Cultural Sanctuary',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: BookOnWhatsappCard(),
                    ),
                    BookingSegmentTabs(activeCount: 0, invoiceCount: 0, open: (_) {}),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: const ResortExperiencesGrid(experiences: AsyncValue.data(cards)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/bookings_home_${width.toInt()}_$name.png'),
        );
      });
    }
  }
}
