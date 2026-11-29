// Tests for the Bookings home's pieces: the live Resort Experiences cards and
// public settings parsing, the icon and badge mapping, the status words, and the
// card's tap and screen-reader name.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:igongo/shared/bookings/domain/booking_status_label.dart';
import 'package:igongo/shared/bookings/domain/resort_experience.dart';
import 'package:igongo/shared/bookings/presentation/home/experience_style.dart';
import 'package:igongo/shared/bookings/presentation/home/experience_tile.dart';
import 'package:igongo/shared/public_settings/domain/public_settings.dart';

import '../../../support/pump_component.dart';

void main() {
  test('a resort card reads its fields from the settings JSON, empty when missing', () {
    final card = ResortExperience.fromJson({'title': 'Accommodations', 'priceLabel': 'From', 'priceText': 'UGX 180K'});
    expect(card.title, 'Accommodations');
    expect(card.priceText, 'UGX 180K');
    expect(card.subtitle, isEmpty);
    expect(card.icon, 'stay');
  });

  test('public settings give the address, the banner and the cards in the order saved', () {
    final settings = PublicSettings.fromJson({
      'hotel': {'address': 'Mbarara, Uganda', 'whatsapp': '256700000000'},
      'branding': {
        'bannerTitle': 'Welcome',
        'bannerSubtitle': 'Hospitality',
        'bannerTag': 'Tag',
        'resortExperiences': [
          {'title': 'First'},
          {'title': 'Second'},
        ],
      },
    });
    expect(settings.address, 'Mbarara, Uganda');
    expect(settings.bannerTitle, 'Welcome');
    expect(settings.experiences.map((e) => e.title), ['First', 'Second']);
  });

  test('with no settings saved, the banner is empty and there are no cards (no sample values)', () {
    final settings = PublicSettings.fromJson({});
    expect(settings.bannerTitle, isEmpty);
    expect(settings.experiences, isEmpty);
  });

  test('each kind of experience has its icon, and an unknown kind shows the house icon', () {
    expect(experienceIcon('museum'), isNot(experienceIcon('stay')));
    expect(experienceIcon('unknown-kind'), experienceIcon('stay'));
  });

  test('booking status codes read as words, and unknown codes show as they are', () {
    expect(bookingStatusLabel('awaiting_payment'), 'Awaiting payment');
    expect(bookingStatusLabel('checked_in'), 'Checked in');
    expect(bookingStatusLabel('something_new'), 'something_new');
  });

  bothModes('a resort card has its name for screen readers', (tester, dark) async {
    await pumpComponent(
      tester,
      const SizedBox(
        width: 170,
        height: 210,
        child: const ExperienceTile(
          experience: ResortExperience(
            title: 'Accommodations',
            subtitle: 'Chalets',
            badge: 'Chalet Stay',
            priceLabel: 'From',
            priceText: 'UGX 180K',
            icon: 'stay',
          ),
        ),
      ),
      dark: dark,
    );
    expect(find.bySemanticsLabel('Accommodations'), findsOneWidget);
  });
}
