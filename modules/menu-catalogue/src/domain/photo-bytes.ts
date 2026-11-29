/**
 * Checks what a photo really is from its first bytes (its "magic numbers"),
 * never from the name or the type the uploader claims. Only JPEG, PNG and WebP
 * are accepted, so nothing else is ever stored or served.
 */

/** The media types a menu photo may have. */
export type PhotoType = "image/jpeg" | "image/png" | "image/webp";

/**
 * The media type of [bytes], or null when they are not a JPEG, PNG or WebP.
 * JPEG starts FF D8 FF; PNG starts with 89 'PNG'; WebP is 'RIFF' .... 'WEBP'.
 */
export function sniffPhotoType(bytes: Uint8Array): PhotoType | null {
  // Step 1: JPEG, the three marker bytes at the start.
  if (bytes.length >= 3 && bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) return "image/jpeg";
  // Step 2: PNG, the eight-byte signature.
  if (bytes.length >= 8 && [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a].every((b, i) => bytes[i] === b)) return "image/png";
  // Step 3: WebP, 'RIFF' at 0 and 'WEBP' at 8.
  const text = (from: number, to: number) => String.fromCharCode(...bytes.slice(from, to));
  if (bytes.length >= 12 && text(0, 4) === "RIFF" && text(8, 12) === "WEBP") return "image/webp";
  // Step 4: anything else is refused.
  return null;
}
