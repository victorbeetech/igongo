/** How the outlets leave the API: each outlet with its thumbnail and gallery. */

import type { MenuPhoto } from "../domain/menu-photo";
import type { MenuSettings } from "../domain/menu-settings";
import { isOpenAt } from "../domain/open-now";
import { galleryView } from "./gallery-view";

/** The outlets of [settings], each with its photos ([photos] for all outlets) and whether it is open at [now]. */
export function outletsView(settings: MenuSettings, photos: MenuPhoto[], origin: string, now: Date) {
  return settings.outlets.map((o) => ({
    ...o,
    // Open right now, for the guest app: the hours and any temporary closure, in Kampala time.
    open: isOpenAt(o, now),
    ...galleryView(photos.filter((p) => p.owner.kind === "outlet" && p.owner.key === o.key), origin),
  }));
}
