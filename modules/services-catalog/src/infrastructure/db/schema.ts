/**
 * The services catalogue's own Postgres schema, `services`. The `services`
 * table is also the booking kit's offerings table, so the kit books, prices
 * and checks in each service from these same rows. Its bookings and settings
 * come from the kit. No other module reads these tables.
 * Change this file, then run `pnpm db:generate`.
 */

import { bookingTables, OFFERING_KINDS } from "@igongo/bookings-kit";
import { boolean, index, integer, jsonb, pgSchema, text, timestamp } from "drizzle-orm/pg-core";
import type { PayOption } from "../../domain/pay-option";

export const servicesSchema = pgSchema("services");

/**
 * Every service the hotel sells. Rows are switched off or deleted, never
 * left behind, and bookings keep their own copy of the name.
 * Columns from `id` to `updated_at` are the kit's offering columns; the rest are the catalogue's.
 */
export const services = servicesSchema.table(
  "services",
  {
    id: text("id").primaryKey(),
    /** The booking type: nights (stays), slot (time slot), stock (quantity) or enquiry (request). */
    kind: text("kind", { enum: OFFERING_KINDS }).notNull(),
    name: text("name").notNull(),
    description: text("description"),
    price: integer("price").notNull(),
    capacity: integer("capacity").notNull(),
    slots: jsonb("slots").$type<string[]>().notNull(),
    onDate: text("on_date"),
    photoUrl: text("photo_url"),
    details: jsonb("details").$type<Record<string, string>>().notNull(),
    active: boolean("active").notNull(),
    visibleToClients: boolean("visible_to_clients").notNull(),
    sortOrder: integer("sort_order").notNull(),
    updatedAt: timestamp("updated_at", { withTimezone: true }).notNull(),
    /** Shelf the app groups it under (free text). */
    category: text("category").notNull().default(""),
    /** Icon key from the app's icon set, or null for the default. */
    iconKey: text("icon_key"),
    /** Photo links, cover first. */
    photos: jsonb("photos").$type<string[]>().notNull().default([]),
    /** First and last bookable day (YYYY-MM-DD), or null for no limit. */
    dateFrom: text("date_from"),
    dateTo: text("date_to"),
    /** Pay options allowed for this service. */
    payOptions: jsonb("pay_options").$type<PayOption[]>().notNull().default(["now", "arrival"]),
  },
  (t) => [index("services_sort_idx").on(t.sortOrder, t.name)],
);

/** The kit's bookings and settings, in this schema. */
export const { bookings, settings } = bookingTables(servicesSchema);
