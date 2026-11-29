/** Where gallery photos are kept (their details; the bytes are in the blob store). */

import type { MenuPhoto, PhotoOwner, PhotoOwnerKind } from "../../domain/menu-photo";

export interface MenuPhotoRepository {
  byId(id: string): Promise<MenuPhoto | null>;
  /** The gallery of one owner, in gallery order. */
  forOwner(owner: PhotoOwner): Promise<MenuPhoto[]>;
  /** The galleries of several owners of one kind, in gallery order. */
  forOwners(kind: PhotoOwnerKind, keys: string[]): Promise<MenuPhoto[]>;
  /** Adds or replaces one photo's details. */
  save(photo: MenuPhoto): Promise<void>;
  /** Removes one photo's details. */
  delete(id: string): Promise<void>;
  /** Makes photo [photoId] the only thumbnail of [owner]. */
  setThumbnail(owner: PhotoOwner, photoId: string): Promise<void>;
}
