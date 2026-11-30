/**
 * Photos of the menu: each dish (item) and each restaurant (outlet) keeps a
 * gallery of many photos, with one of them chosen as the thumbnail. The dish
 * card and the outlet card show the thumbnail; the dish page shows them all.
 */

/** What a photo belongs to: a dish ("item") or a restaurant ("outlet"). */
export type PhotoOwnerKind = "item" | "outlet";

/** The owner of a gallery: its kind and its key (the item ID or the outlet key). */
export interface PhotoOwner {
  kind: PhotoOwnerKind;
  key: string;
}

/** One stored photo of a gallery. */
export interface MenuPhoto {
  id: string;
  /** Which dish or outlet the photo belongs to. */
  owner: PhotoOwner;
  /** Position in the gallery, from 0; set by reordering. */
  sortOrder: number;
  /** The checked media type: image/jpeg, image/png or image/webp. */
  type: string;
  /** Where the bytes are kept in the blob store. */
  key: string;
  /** True for the one the card shows. Exactly one photo per gallery is the thumbnail (when there are photos). */
  thumbnail: boolean;
  createdAt: Date;
}

/** Most photos one gallery may hold. */
export const MAX_PHOTOS_PER_OWNER = 30;

/** Largest photo accepted, in bytes (5 MB). */
export const MAX_PHOTO_BYTES = 5 * 1024 * 1024;

/** The blob-store key for photo [photoId] of [owner]. */
export function photoKey(owner: PhotoOwner, photoId: string): string {
  return `menu/${owner.kind}s/${owner.key}/${photoId}`;
}

/** The address the API serves a photo at, relative to the API's origin. */
export function photoPath(photoId: string): string {
  return `/api/menu/photos/${photoId}`;
}
