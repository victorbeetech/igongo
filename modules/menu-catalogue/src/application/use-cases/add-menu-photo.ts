/**
 * Adds one photo to a dish's or an outlet's gallery (S61-03, S61-02). The
 * type is checked from the bytes; the first photo of a gallery becomes its
 * thumbnail. The change goes to the Audit Trail.
 */

import { AppError, newId, recordChange } from "@igongo/core";
import { MAX_PHOTOS_PER_OWNER, MAX_PHOTO_BYTES, photoKey, type MenuPhoto, type PhotoOwner } from "../../domain/menu-photo";
import { sniffPhotoType } from "../../domain/photo-bytes";
import { ownerName } from "../owner";
import type { MenuDeps } from "../menu-deps";

/** Stores [bytes] as the next photo of [owner]. @throws AppError when the file is too big, not a photo, the gallery is full, the owner is missing, or storage is off */
export async function addMenuPhoto(deps: MenuDeps, owner: PhotoOwner, bytes: Uint8Array<ArrayBuffer>): Promise<MenuPhoto> {
  // Step 1: the owner must exist, and storage must be set up.
  const name = await ownerName(deps, owner);
  if (!deps.blobs) throw new AppError("not_configured", "Photo storage is not set up yet.");
  // Step 2: the file must be a small JPEG, PNG or WebP.
  if (bytes.length > MAX_PHOTO_BYTES) throw new AppError("bad_request", "A photo can be at most 5 MB.");
  const type = sniffPhotoType(bytes);
  if (!type) throw new AppError("bad_request", "Photos must be JPEG, PNG or WebP.");
  // Step 3: the gallery has room; the new photo goes last, and is the thumbnail if there is none yet.
  const existing = await deps.photos.forOwner(owner);
  if (existing.length >= MAX_PHOTOS_PER_OWNER) throw new AppError("bad_request", `A gallery can hold at most ${MAX_PHOTOS_PER_OWNER} photos.`);
  const sortOrder = existing.reduce((max, p) => Math.max(max, p.sortOrder), -1) + 1;
  const id = newId("pho");
  const photo: MenuPhoto = { id, owner, sortOrder, type, key: photoKey(owner, id), thumbnail: !existing.some((p) => p.thumbnail), createdAt: deps.change.now };
  // Step 4: save the bytes, then the details.
  await deps.blobs.put(photo.key, bytes, type);
  await deps.photos.save(photo);
  await recordChange(deps.change, { module: "menu-catalogue", action: `${owner.kind}.photo_added`, recordType: owner.kind === "item" ? "menu_item" : "outlet", recordId: owner.key, summary: `Added a photo to ${name}` });
  return photo;
}
