/**
 * Deletes one photo from a gallery. If it was the thumbnail, the first photo
 * left becomes the thumbnail. Audited.
 */

import { recordChange } from "@igongo/core";
import type { PhotoOwner } from "../../domain/menu-photo";
import { ownerName } from "../owner";
import type { MenuDeps } from "../menu-deps";
import { photoOfOwner } from "../photo-of-owner";

/** Removes photo [photoId] of [owner] and its bytes. @throws AppError not_found */
export async function removeMenuPhoto(deps: MenuDeps, owner: PhotoOwner, photoId: string): Promise<void> {
  // Step 1: the photo must belong to this owner.
  const name = await ownerName(deps, owner);
  const photo = await photoOfOwner(deps, owner, photoId);
  // Step 2: delete the bytes and the details.
  await deps.blobs?.delete(photo.key);
  await deps.photos.delete(photoId);
  // Step 3: if it was the thumbnail, the first photo left takes its place.
  if (photo.thumbnail) {
    const next = (await deps.photos.forOwner(owner))[0];
    if (next) await deps.photos.setThumbnail(owner, next.id);
  }
  await recordChange(deps.change, { module: "menu-catalogue", action: `${owner.kind}.photo_removed`, recordType: owner.kind === "item" ? "menu_item" : "outlet", recordId: owner.key, summary: `Removed a photo of ${name}` });
}
