/**
 * Builds the services catalogue's booking deps (bookings, payment and
 * check-in through the kit) on the `services` tables. Used by the gateway.
 */

import { bookingsDeps, type BookingsDeps, type BookingTables } from "@igongo/bookings-kit";
import type { ChangeContext, Database } from "@igongo/core";
import { servicesModule } from "../domain/service-module";
import { bookings, services, settings } from "./db/schema";

/**
 * The services table plays the kit's offerings table. It has every column the
 * kit reads and writes, plus the catalogue's own. The kit's queries go through
 * the table object, so its Postgres name (`services`, not `offerings`) only
 * differs in the type, which is why the cast is needed.
 */
const tables = { offerings: services, bookings, settings } as unknown as BookingTables;

/** The booking deps for one request: the services table is the kit's offerings. */
export const servicesBookingDeps = (db: Database, change: ChangeContext): BookingsDeps => bookingsDeps(servicesModule, tables, db, change);
