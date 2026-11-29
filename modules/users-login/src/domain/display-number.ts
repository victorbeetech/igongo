/**
 * A person's ID: the number on their profile screen, which the super admin
 * types in to find them, and which is written on their NFC staff card.
 *
 * It is 6 to 10 plain digits, random, never sequential and never reused. The
 * database picks it when the account is created (see migration 0003). It is
 * separate from the internal account ID (`user_<id>`), which the API uses
 * inside the system and nobody types.
 */

/** The smallest ID: six digits. It never starts with a zero. */
export const MIN_DISPLAY_NUMBER = 100000;

/** The largest ID: ten digits. */
export const MAX_DISPLAY_NUMBER = 9999999999;

/** True for a string of 6 to 10 digits, and nothing else. */
export function isDisplayNumber(text: string): boolean {
  return /^\d{6,10}$/.test(text) && Number(text) >= MIN_DISPLAY_NUMBER;
}

/**
 * Formats an ID as the plain digits shown to people and written on cards.
 * Throws on anything that is not a whole number in the 6 to 10 digit range.
 */
export function formatDisplayNumber(n: number): string {
  if (!Number.isSafeInteger(n) || n < MIN_DISPLAY_NUMBER || n > MAX_DISPLAY_NUMBER) {
    throw new RangeError(`An ID must be a whole number from ${MIN_DISPLAY_NUMBER} to ${MAX_DISPLAY_NUMBER}, got ${n}`);
  }
  return String(n);
}
