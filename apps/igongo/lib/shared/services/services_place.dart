// Where the hotel's services catalogue lives in the API. Every service the super
// admin adds is booked through this one place, using the booking kit's endpoints
// (`/api/services/offerings`, `/bookings`), so no screen is built per service.

import '../bookings/domain/booking_place.dart';
import '../bookings/domain/offering.dart';

/// The services catalogue as a booking place: the API path, the payments module key and the unit word.
const servicesPlace = BookingPlace(path: '/api/services', module: 'services', unit: 'service');

/// The id the Home and Bookings cards use to open the services list (not a real screen id).
const servicesEntryId = 'services';

/// The words for a service's booking type, shown under its name when it has no description.
String servicesKindLabel(Offering o) => switch (o.kind) {
  'nights' => 'Stay',
  'slot' => 'Book a time',
  'stock' => 'Shop',
  'enquiry' => 'Request',
  _ => 'Service',
};
