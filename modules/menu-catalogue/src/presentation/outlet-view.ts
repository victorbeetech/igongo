/** How the outlets leave the API: each outlet with its thumbnail and gallery. */

import type { MenuPhoto } from "../domain/menu-photo";
import type { MenuSettings } from "../domain/menu-settings";
import { galleryView } from "./gallery-view";

/** The outlets of [settings], each with its photos ([photos] for all outlets). */
export function outletsView(settings: MenuSettings, photos: MenuPhoto[], origin: string) {
  return settings.outlets.map((o) => ({ ...o, ...galleryView(photos.filter((p) => p.owner.kind === "outlet" && p.owner.key === o.key), origin) }));
}
