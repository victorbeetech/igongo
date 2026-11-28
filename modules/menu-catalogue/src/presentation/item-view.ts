/** How a menu item leaves the API: today's availability, plus its thumbnail and gallery. */

import type { MenuPhoto } from "../domain/menu-photo";
import { isAvailable, type MenuItem } from "../domain/menu-item";
import { galleryView } from "./gallery-view";

/** The item with [photos] (its gallery, in order), available at [now], with full photo addresses. */
export function itemView(item: MenuItem, photos: MenuPhoto[], now: Date, origin: string) {
  const gallery = galleryView(photos, origin);
  // The gallery thumbnail wins; an old address is shown only for a dish with no gallery yet.
  return { ...item, available: isAvailable(item, now), ...gallery, photoUrl: gallery.photoUrl ?? item.photoUrl };
}
