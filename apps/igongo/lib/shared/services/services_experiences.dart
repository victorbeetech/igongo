// Turns the services catalogue into the cards the Bookings tab and the Home grid show.
// The cards are built only from what the API sent, so a service the super admin adds
// appears with no code change. The icon is a generic one per booking type, until a
// service's own icon reaches the app.

import '../bookings/domain/offering.dart';
import '../bookings/domain/resort_experience.dart';
import '../format/ugx.dart';
import 'services_place.dart';

/// The icon key for a booking type: stay, spa (time slot), events (request) or shop (stock).
String servicesIconKey(Offering o) => switch (o.kind) {
  'nights' => 'stay',
  'slot' => 'spa',
  'stock' => 'shop',
  'enquiry' => 'events',
  _ => 'stay',
};

/// One Bookings card per service, in the order the API sends them.
List<ResortExperience> experiencesOf(List<Offering> services) => [
  for (final o in services)
    ResortExperience(
      title: o.name,
      subtitle: (o.description ?? '').isEmpty ? servicesKindLabel(o) : o.description!,
      badge: servicesKindLabel(o),
      // A price of zero means the admin has not set one yet, so no price is shown.
      priceLabel: o.price > 0 ? 'From' : '',
      priceText: o.price > 0 ? ugx(o.price) : '',
      icon: servicesIconKey(o),
    ),
];
