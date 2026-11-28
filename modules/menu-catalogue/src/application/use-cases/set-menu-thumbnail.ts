/** Chooses which photo of a gallery is its thumbnail, the one the card shows. Audited. */

import { recordChange } from "@igongo/core";
import type { PhotoOwner } from "../../domain/menu-photo";
import { ownerName } from "../owner";
import type { MenuDeps } from "../menu-deps";
import { photoOfOwner } from "../photo-of-owner";

/** Makes photo [photoId] the thumbnail of [owner]. @throws AppError not_found */
export async function setMenuThumbnail(deps: MenuDeps, owner: PhotoOwner, photoId: string): Promise<void> {
  const name = await ownerName(deps, owner);
  await photoOfOwner(deps, owner, photoId);
  await deps.photos.setThumbnail(owner, photoId);
  await recordChange(deps.change, { module: "menu-catalogue", action: `${owner.kind}.thumbnail_set`, recordType: owner.kind === "item" ? "menu_item" : "outlet", recordId: owner.key, summary: `Changed the thumbnail of ${name}` });
}
