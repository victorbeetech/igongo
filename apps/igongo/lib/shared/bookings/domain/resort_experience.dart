// One Resort Experiences card on the Bookings tab, as the super admin set it in
// the public settings (branding.resortExperiences). The app shows only the fields
// that are filled in; nothing here is a sample value.

import '../../api/api_client.dart';

/// One Resort Experiences card.
class ResortExperience {
  /// Creates a card.
  const ResortExperience({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.priceLabel,
    required this.priceText,
    required this.icon,
  });

  /// Reads one card from the API's JSON; missing fields read as empty text.
  factory ResortExperience.fromJson(Json json) => ResortExperience(
    title: '${json['title'] ?? ''}',
    subtitle: '${json['subtitle'] ?? ''}',
    badge: '${json['badge'] ?? ''}',
    priceLabel: '${json['priceLabel'] ?? ''}',
    priceText: '${json['priceText'] ?? ''}',
    icon: '${json['icon'] ?? 'stay'}',
  );

  /// The card's name, such as `Accommodations`.
  final String title;

  /// The short line under the name.
  final String subtitle;

  /// The chip on the picture (empty for none).
  final String badge;

  /// The word before the price, such as `From` (empty for none).
  final String priceLabel;

  /// The price as written by the super admin, such as `UGX 180K` (empty for none).
  final String priceText;

  /// The icon key: stay, dining, museum, hike, pool, spa, events or shop.
  final String icon;
}
