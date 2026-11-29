/** Zod schemas for Menus & Catalogue request bodies and queries. */

import { z } from "zod";

const key = z.string().regex(/^[a-z0-9-]{2,40}$/);
const money = z.number().int().min(0).max(100_000_000);

const optionGroup = z.object({
  key,
  name: z.string().trim().min(1).max(60),
  required: z.boolean(),
  multiple: z.boolean(),
  choices: z.array(z.object({ key, name: z.string().trim().min(1).max(60), priceDelta: z.number().int().min(-10_000_000).max(10_000_000) })).min(1).max(30),
});

/**
 * The item fields with no defaults. A PATCH must not invent values for the fields it
 * leaves out, so the defaults below are only added when an item is created.
 */
const itemFields = {
  outlet: key,
  section: z.string().trim().min(1).max(60),
  name: z.string().trim().min(2).max(120),
  description: z.string().trim().max(1000).nullable(),
  price: money,
  prepMinutes: z.number().int().min(0).max(24 * 60),
  calories: z.number().int().min(0).max(10_000).nullable(),
  serves: z.number().int().min(1).max(50).nullable(),
  compareAtPrice: money.nullable(),
  options: z.array(optionGroup).max(10),
  tags: z.array(key).max(10),
  allergens: z.array(key).max(15),
  active: z.boolean(),
  visibleToClients: z.boolean(),
  sortOrder: z.number().int().min(0).max(10_000),
};

/** `POST /menu/items`: every field; the optional ones take their defaults (null, none, on). */
export const itemBody = z.object({
  ...itemFields,
  description: itemFields.description.default(null),
  calories: itemFields.calories.default(null),
  serves: itemFields.serves.default(null),
  compareAtPrice: itemFields.compareAtPrice.default(null),
  options: itemFields.options.default([]),
  tags: itemFields.tags.default([]),
  allergens: itemFields.allergens.default([]),
  active: itemFields.active.default(true),
  visibleToClients: itemFields.visibleToClients.default(true),
  sortOrder: itemFields.sortOrder.default(0),
});

/** `PATCH /menu/items/:id`: any of the fields; a field left out keeps its saved value. */
export const itemPatch = z.object(itemFields).partial();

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

/** One `HH:MM` clock time (24 hour). */
const clockTime = z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/, "Use a time such as 07:30.");

/** A venue's opening hours: seven days, Sunday first; a null day is closed. Null for no hours (always open). */
export const outletHours = z.array(z.object({ open: clockTime, close: clockTime }).nullable()).length(7).nullable();

/** The closed-for-now note a guest sees (up to 120 letters), or null for none. */
const closedNote = z.string().trim().max(120).nullable();

/** The short line guests read about a venue (up to 160 letters), or null for none. */
const outletDescription = z.string().trim().max(160).nullable();

/** `PATCH /menu/outlets/:key`: any of the name, the guest switch, the hours, the temporary closure and its note; at least one is needed. */
export const outletPatch = z
  .object({
    name: z.string().trim().min(2).max(60).optional(),
    clientVisible: z.boolean().optional(),
    hours: outletHours.optional(),
    temporarilyClosed: z.boolean().optional(),
    closedNote: closedNote.optional(),
    description: outletDescription.optional(),
  })
  .refine((v) => Object.values(v).some((x) => x !== undefined), { message: "Change the name, the guest switch, the hours, the closure or the description." });

/** `PUT /menu/settings`. */
export const settingsBody = z.object({
  outlets: z
    .array(z.object({ key, name: z.string().trim().min(2).max(60), hours: outletHours.optional(), temporarilyClosed: z.boolean().optional(), closedNote: closedNote.optional(), description: outletDescription.optional() }))
    .max(30),
  clientOutlets: z.array(key).max(30),
  // The fixed lists the meal form picks from. Optional, so an older app that sends no lists still saves.
  sections: z.array(z.string().trim().min(2).max(40)).max(60).default([]),
  tags: z.array(key).max(60).default([]),
  allergens: z.array(key).max(60).default([]),
});

/** `GET /menu/search?q=`: what the guest typed in global search, 2 to 60 characters once trimmed. */
export const searchQuery = z.object({ q: z.string().trim().min(2).max(60) });
