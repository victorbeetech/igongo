/** Zod schemas for Menus & Catalogue request bodies and queries. */

import { z } from "zod";
import { DEFAULT_HOURS } from "../domain/menu-settings";

const key = z.string().regex(/^[a-z0-9-]{2,40}$/);
const money = z.number().int().min(0).max(100_000_000);

const optionGroup = z.object({
  key,
  name: z.string().trim().min(1).max(60),
  required: z.boolean(),
  multiple: z.boolean(),
  choices: z.array(z.object({ key, name: z.string().trim().min(1).max(60), priceDelta: z.number().int().min(-10_000_000).max(10_000_000) })).min(1).max(30),
});

/** `POST /menu/items` (all fields) and `PATCH /menu/items/:id` (any of them). */
export const itemBody = z.object({
  outlet: key,
  section: z.string().trim().min(1).max(60),
  name: z.string().trim().min(2).max(120),
  description: z.string().trim().max(1000).nullable().default(null),
  price: money,
  prepMinutes: z.number().int().min(0).max(24 * 60),
  options: z.array(optionGroup).max(10).default([]),
  tags: z.array(key).max(10).default([]),
  allergens: z.array(key).max(15).default([]),
  active: z.boolean().default(true),
  visibleToClients: z.boolean().default(true),
  sortOrder: z.number().int().min(0).max(10_000).default(0),
});
export const itemPatch = itemBody.partial();

/** `POST /menu/items/:id/photos`: one photo as base64, so the web sends plain JSON. The type is re-checked from the bytes. */
export const photoBody = z.object({
  data: z.string().min(4).max(8_000_000),
});

/** `PUT /menu/items/:id/photos/order`: every photo of the item, in its new gallery order. */
export const photoOrderBody = z.object({ photoIds: z.array(z.string().min(1).max(80)).max(30) });

/** `GET /menu/items`. */
export const itemsQuery = z.object({ outlet: key.optional(), all: z.enum(["1"]).optional() });

/** `POST /menu/items/:id/stock`. */
export const stockBody = z.object({ inStock: z.boolean() });

/** `POST /menu/outlets`: a new venue's name (2 to 60 letters) and whether guests see it straight away. */
export const outletBody = z.object({ name: z.string().trim().min(2).max(60), clientVisible: z.boolean().default(true) });

/** `PATCH /menu/outlets/:key`: any of the name and the guest switch; at least one is needed. */
export const outletPatch = z
  .object({ name: z.string().trim().min(2).max(60).optional(), clientVisible: z.boolean().optional() })
  .refine((v) => v.name !== undefined || v.clientVisible !== undefined, { message: "Change the name or the guest switch." });

/** A time of day, "HH:MM" on the 24-hour clock. */
const clock = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/, "Use a time such as 08:30.");

/** One day's hours: closed, or open and close times (closing after opening; hours do not cross midnight). */
const dayHours = z
  .object({ day: z.number().int().min(0).max(6), closed: z.boolean(), open: clock, close: clock })
  .refine((d) => d.closed || d.open < d.close, { message: "Closing time must be after opening time." });

/** A restaurant on the settings save: its name, seven days of hours, and whether it is closed for now. */
const outletSetting = z.object({
  key,
  name: z.string().trim().min(2).max(60),
  hours: z.array(dayHours).length(7).default(DEFAULT_HOURS),
  temporarilyClosed: z.boolean().default(false),
  closedNote: z.string().trim().max(120).default(""),
});

/** `PUT /menu/settings`: the whole settings, restaurants with their hours included. */
export const settingsBody = z.object({
  outlets: z.array(outletSetting).max(30),
  clientOutlets: z.array(key).max(30),
  // The fixed lists the meal form picks from. Optional, so an older app that sends no lists still saves.
  sections: z.array(z.string().trim().min(2).max(40)).max(60).default([]),
  tags: z.array(key).max(60).default([]),
  allergens: z.array(key).max(60).default([]),
});

/** `GET /menu/search?q=`: what the guest typed in global search, 2 to 60 characters once trimmed. */
export const searchQuery = z.object({ q: z.string().trim().min(2).max(60) });
