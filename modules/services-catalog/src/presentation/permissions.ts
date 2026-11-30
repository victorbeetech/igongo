/**
 * Permission keys the services catalogue checks. The super admin gives them to roles.
 * Bookings keys come from the kit, so `services.bookings.*` works like every booking module.
 */

import { bookingPermissions } from "@igongo/bookings-kit";
import { servicesModule } from "../domain/service-module";

export const SERVICES_PERMISSIONS = {
  ...bookingPermissions(servicesModule.key),
} as const;
