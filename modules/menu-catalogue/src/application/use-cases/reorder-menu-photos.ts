/**
 * Sets the gallery order of an owner's photos. [photoIds] must list every
 * photo of the gallery exactly once; each photo's position becomes its sort order.
 */

import { AppError, recordChange } from "@igongo/core";
import type { PhotoOwner } from "../../domain/menu-photo";
import { ownerName } from "../owner";
import type { MenuDeps } from "../menu-deps";

/** @throws AppError bad_request when the list is not exactly the gallery's photos */
export async function reorderMenuPhotos(deps: MenuDeps, owner: PhotoOwner, photoIds: string[]): Promise<void> {
  // Step 1: the list must hold exactly this gallery's photos, each once.
  const name = await ownerName(deps, owner);
  const current = await deps.photos.forOwner(owner);
  const known = new Set(current.map((p) => p.id));
  if (photoIds.length !== current.length || new Set(photoIds).size !== photoIds.length || !photoIds.every((id) => known.has(id))) {
    throw new AppError("bad_request", "The photo order does not match the gallery.");
  }
  // Step 2: save each photo at its new position.
  const byId = new Map(current.map((p) => [p.id, p]));
  for (const [sortOrder, id] of photoIds.entries()) {
    const photo = byId.get(id);
    if (photo) await deps.photos.save({ ...photo, sortOrder });
  }
  await recordChange(deps.change, { module: "menu-catalogue", action: `${owner.kind}.photos_reordered`, recordType: owner.kind === "item" ? "menu_item" : "outlet", recordId: owner.key, summary: `Reordered the photos of ${name}` });
}
