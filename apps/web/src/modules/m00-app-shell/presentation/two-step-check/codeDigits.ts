// Helpers for the six code boxes of the two-step check. Pure functions, so
// they are easy to read and test: they keep only digits, and spread a pasted
// or auto-filled code across the boxes.

/** How many digits the authenticator code has. */
export const CODE_LENGTH = 6;

/** Six empty boxes, one per digit. */
export function emptyCells(): string[] {
  // Step 1: one empty string per box.
  return Array.from({ length: CODE_LENGTH }, () => "");
}

/** Keeps only the digits in [text], so spaces and dashes from a paste are dropped. */
export function onlyDigits(text: string): string {
  // Step 1: remove every character that is not 0 to 9.
  return text.replace(/\D/g, "");
}

/** The result of putting typed digits into the boxes. */
export interface SpreadResult {
  /** The boxes after the digits are placed. */
  cells: string[];
  /** The box that should take focus next (the last one filled, at most). */
  focus: number;
}

/**
 * Puts the digits of [typed] into [cells] one per box, starting at box
 * [start]. Extra digits past the last box are dropped. Boxes before [start]
 * are kept as they are.
 */
export function spreadDigits(cells: string[], start: number, typed: string): SpreadResult {
  // Step 1: copy the boxes so the caller's array is not changed.
  const next = [...cells];
  let index = start;
  // Step 2: write each digit into the next box, stopping at the last box.
  for (const digit of onlyDigits(typed)) {
    if (index >= CODE_LENGTH) break;
    next[index] = digit;
    index += 1;
  }
  // Step 3: focus the box after the last digit written, but never past the last box.
  return { cells: next, focus: Math.min(index, CODE_LENGTH - 1) };
}
