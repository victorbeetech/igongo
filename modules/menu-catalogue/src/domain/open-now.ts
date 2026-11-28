/** Whether a restaurant is open at a given moment, in Kampala time. */

import type { OutletSetting } from "./menu-settings";

/** Kampala is UTC+3 all year (no daylight saving). */
const KAMPALA_OFFSET_MS = 3 * 60 * 60 * 1000;

/** "08:30" -> 510 (minutes after midnight). */
const minutesOf = (hhmm: string): number => {
  const [h = 0, m = 0] = hhmm.split(":").map(Number);
  return h * 60 + m;
};

/** True when [outlet] is open at [now]: not temporarily closed, and inside its hours for that Kampala day. Hours never cross midnight. */
export function isOpenAt(outlet: OutletSetting, now: Date): boolean {
  // Step 1: a temporary closure beats the hours.
  if (outlet.temporarilyClosed) return false;
  // Step 2: the Kampala wall clock as UTC fields, and the day with Monday as 0.
  const local = new Date(now.getTime() + KAMPALA_OFFSET_MS);
  const day = (local.getUTCDay() + 6) % 7;
  const hours = outlet.hours.find((h) => h.day === day);
  if (!hours || hours.closed) return false;
  // Step 3: inside the opening window (closing time itself is already closed).
  const minute = local.getUTCHours() * 60 + local.getUTCMinutes();
  return minute >= minutesOf(hours.open) && minute < minutesOf(hours.close);
}
