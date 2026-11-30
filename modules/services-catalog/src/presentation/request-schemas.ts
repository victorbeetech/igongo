/** Zod schemas for the services catalogue's request bodies and queries (super admin add and edit). */

import { OFFERING_KINDS } from "@igongo/bookings-kit";
import { z } from "zod";
import { PAY_OPTIONS } from "../domain/pay-option";

const time = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/);
const day = z.iso.date();
const money = z.number().int().min(0).max(1_000_000_000);
const key = z.string().regex(/^[a-z0-9-]{2,40}$/);

/**
 * `POST /catalog` (all required fields) and `PATCH /catalog/:id` (any of them).
 * Photos are links to images in the hotel's media store, cover first.
 */
export const serviceBody = z.object({
  kind: z.enum(OFFERING_KINDS),
  name: z.string().trim().min(2).max(120),
  description: z.string().trim().max(2000).nullable().default(null),
  category: z.string().trim().max(60).default(""),
  iconKey: key.nullable().default(null),
  photos: z.array(z.url()).max(12).default([]),
  price: money,
  capacity: z.number().int().min(0).max(100_000),
  slots: z.array(time).max(48).default([]),
  onDate: day.nullable().default(null),
  dateFrom: day.nullable().default(null),
  dateTo: day.nullable().default(null),
  details: z.record(z.string().max(40), z.string().max(300)).default({}),
  payOptions: z.array(z.enum(PAY_OPTIONS)).min(1).max(2).default(["now", "arrival"]),
  active: z.boolean().default(true),
  visibleToClients: z.boolean().default(true),
  sortOrder: z.number().int().min(0).max(10_000).default(0),
});
export const servicePatch = serviceBody.partial();

/** `GET /catalog?all=1`: staff ask for every service, hidden ones too. */
export const catalogQuery = z.object({ all: z.enum(["1"]).optional() });
