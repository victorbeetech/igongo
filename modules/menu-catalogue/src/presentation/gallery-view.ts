/**
 * How a gallery leaves the API: the thumbnail's full address and every photo
 * with its full address. Stored addresses are relative to the API, so they
 * are made absolute with the origin the request came in on.
 */

import { photoPath, type MenuPhoto } from "../domain/menu-photo";

/** One photo as the apps and the web show it. */
export interface GalleryPhotoView {
  id: string;
  /** Full address of the photo's picture. */
  url: string;
  sortOrder: number;
  /** True for the one the card shows. */
  thumbnail: boolean;
}

/** The thumbnail and the gallery of one dish or outlet. */
export interface GalleryView {
  /** Full address of the thumbnail, or null when there is no photo yet. */
  photoUrl: string | null;
  photos: GalleryPhotoView[];
}

/** The gallery [photos] (already in order) with full addresses, and the thumbnail's address. */
export function galleryView(photos: MenuPhoto[], origin: string): GalleryView {
  const views = photos.map((p) => ({ id: p.id, url: `${origin}${photoPath(p.id)}`, sortOrder: p.sortOrder, thumbnail: p.thumbnail }));
  return { photoUrl: views.find((p) => p.thumbnail)?.url ?? null, photos: views };
}

/** Makes a stored relative [path] absolute with [origin], or null when there is no path. */
export function absoluteUrl(origin: string, path: string | null): string | null {
  return path ? `${origin}${path}` : null;
}
