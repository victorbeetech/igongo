/**
 * One bookable service the hotel sells (spa treatment, pool pass, museum tour,
 * room stay, event hall, craft product). The super admin creates every one;
 * nothing is built into the app. It extends the booking kit's offering, so the
 * kit books, prices and checks it in with no code change per service.
 */

import type { Offering } from "@igongo/bookings-kit";
import type { PayOption } from "./pay-option";

export interface Service extends Offering {
  /** Shelf the app groups it under, such as "Wellness" (free text, set by the super admin). */
  category: string;
  /** A key of the icon set the app draws, such as "spa" (null shows the category's default icon). */
  iconKey: string | null;
  /** Photo links, first one is the cover. The kit's `photoUrl` mirrors the first one. */
  photos: string[];
  /** First day the service can be booked (YYYY-MM-DD), or null for no start limit. */
  dateFrom: string | null;
  /** Last day the service can be booked (YYYY-MM-DD), or null for no end limit. */
  dateTo: string | null;
  /** Ways to pay; at least one. */
  payOptions: PayOption[];
}
