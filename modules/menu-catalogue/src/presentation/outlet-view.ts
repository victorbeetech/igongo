/**
 * How the outlets leave the API: each outlet with its thumbnail, its gallery,
 * and whether it takes orders right now (`open`).
 */

import { isOpenAt } from "@igongo/core";
import type { MenuPhoto } from "../domain/menu-photo";
import type { MenuSettings } from "../domain/menu-settings";
import { galleryView } from "./gallery-view";

/**
 * The outlets of [settings], each with its photos ([photos] for all outlets).
 * `open` is false while staff have it temporarily closed, or outside its hours at [now].
 */
export function outletsView(settings: MenuSettings, photos: MenuPhoto[], origin: string, now: Date = new Date()) {
  // Step 1: each outlet gets its own photos, and an open flag from its hours and closure.
  return settings.outlets.map((o) => ({
    ...o,
    temporarilyClosed: o.temporarilyClosed ?? false,
    closedNote: o.closedNote ?? null,
    hours: o.hours ?? null,
    open: !o.temporarilyClosed && isOpenAt(o.hours, now),
    ...galleryView(photos.filter((p) => p.owner.kind === "outlet" && p.owner.key === o.key), origin),
  }));
}
