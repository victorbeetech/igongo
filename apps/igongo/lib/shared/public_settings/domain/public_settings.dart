// The public settings the guest app reads: the hotel's address and WhatsApp
// number, and the Bookings tab's banner and Resort Experiences cards. The super
// admin sets all of them; the app shows nothing it has not been given.

import '../../api/api_client.dart';
import '../../bookings/domain/resort_experience.dart';

/// The public settings the guest app uses.
class PublicSettings {
  /// Creates the settings.
  const PublicSettings({
    required this.address,
    required this.whatsapp,
    required this.bannerTitle,
    required this.bannerSubtitle,
    required this.bannerTag,
    required this.experiences,
  });

  /// Reads them from `/api/public/settings` (its `hotel` and `branding` sections).
  factory PublicSettings.fromJson(Json json) {
    // Step 1: each section may be missing, so read it as an empty map then.
    final hotel = (json['hotel'] as Json?) ?? const <String, dynamic>{};
    final branding = (json['branding'] as Json?) ?? const <String, dynamic>{};
    // Step 2: the cards keep the order the super admin set.
    final cards = branding['resortExperiences'] as List<dynamic>? ?? const <dynamic>[];
    return PublicSettings(
      address: '${hotel['address'] ?? ''}',
      whatsapp: '${hotel['whatsapp'] ?? ''}',
      bannerTitle: '${branding['bannerTitle'] ?? ''}',
      bannerSubtitle: '${branding['bannerSubtitle'] ?? ''}',
      bannerTag: '${branding['bannerTag'] ?? ''}',
      experiences: [for (final c in cards) ResortExperience.fromJson(c as Json)],
    );
  }

  /// The hotel's address, shown as the banner's place (such as `Mbarara, Uganda`).
  final String address;

  /// The company WhatsApp number as typed (digits with the country code).
  final String whatsapp;

  /// The banner headline (empty hides it).
  final String bannerTitle;

  /// The line under the banner headline.
  final String bannerSubtitle;

  /// The small tag on the banner (empty hides it).
  final String bannerTag;

  /// The Resort Experiences cards, in order.
  final List<ResortExperience> experiences;
}
