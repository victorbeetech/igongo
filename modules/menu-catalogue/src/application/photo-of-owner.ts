/** Reads one photo that must belong to [owner], for the gallery use cases. */

import { AppError } from "@igongo/core";
import type { MenuPhoto, PhotoOwner } from "../domain/menu-photo";
import type { MenuDeps } from "./menu-deps";

/** The photo [photoId] of [owner]. @throws AppError not_found when it is missing or belongs to another owner */
export async function photoOfOwner(deps: MenuDeps, owner: PhotoOwner, photoId: string): Promise<MenuPhoto> {
  const photo = await deps.photos.byId(photoId);
  if (!photo || photo.owner.kind !== owner.kind || photo.owner.key !== owner.key) throw new AppError("not_found", "Photo not found.");
  return photo;
}
