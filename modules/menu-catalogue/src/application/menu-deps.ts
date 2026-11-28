/** Everything Menus & Catalogue's use cases need, given by the gateway per request. */

import type { BlobStore, ChangeContext } from "@igongo/core";
import type { ItemRepository } from "./ports/item-repository";
import type { MenuPhotoRepository } from "./ports/menu-photo-repository";
import type { MenuSettingsStore } from "./ports/menu-settings-store";

export interface MenuDeps {
  items: ItemRepository;
  /** The photo details of every dish and outlet gallery. */
  photos: MenuPhotoRepository;
  /** Where the photo bytes are kept; null when the R2 bucket is not bound yet. */
  blobs: BlobStore | null;
  settings: MenuSettingsStore;
  change: ChangeContext;
}
