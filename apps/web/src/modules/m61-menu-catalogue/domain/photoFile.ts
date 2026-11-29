// Checks a photo before it is sent, so the owner sees the problem at once.
// The API checks the real bytes again; this only saves a round trip.

/** The picture types the API keeps for dishes. */
export const PHOTO_TYPES = ["image/jpeg", "image/png", "image/webp"] as const;

/** The largest photo, in megabytes (the API refuses bigger ones too). */
export const MAX_PHOTO_MB = 5;

/** The file input's `accept` value, built from the types above. */
export const PHOTO_ACCEPT = PHOTO_TYPES.join(",");

/** The reason [file] cannot be added, or null when it can. */
export function photoProblem(file: File): string | null {
  // Step 1: the type must be one of the kept types.
  if (!(PHOTO_TYPES as readonly string[]).includes(file.type)) return `${file.name}: use a JPEG, PNG or WebP photo.`;
  // Step 2: the size must be within the limit.
  if (file.size > MAX_PHOTO_MB * 1024 * 1024) return `${file.name}: a photo can be at most ${MAX_PHOTO_MB} MB.`;
  return null;
}
