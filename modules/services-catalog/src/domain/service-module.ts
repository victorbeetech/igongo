/**
 * The services catalogue as a booking module: its key (permissions and the
 * audit), the ticket code prefix (`SV-7KQ2MX`) and every booking kind, since
 * any service may be a stay, a slot, a stock item or an enquiry.
 */

import { OFFERING_KINDS, type BookingModule } from "@igongo/bookings-kit";

export const servicesModule: BookingModule = {
  key: "services",
  prefix: "SV",
  kinds: [...OFFERING_KINDS],
  noun: "service",
};
