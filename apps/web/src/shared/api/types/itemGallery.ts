// The answer to every photo change: the item's thumbnail address and its whole gallery.

import type { MenuPhoto } from "./menuPhoto";

export interface ItemGallery {
  /** Full address of the thumbnail, or null when the item has no photo. */
  photoUrl: string | null;
  photos: MenuPhoto[];
}
