/**
 * Opening hours of a venue, in the hotel's time zone.
 * A week is seven days, index 0 = Sunday (the same order as JavaScript's getDay).
 * A day set to null is a day the venue is closed. A week of null (no hours
 * set at all) means the venue is always open.
 */

import { HOTEL_TIME_ZONE, hotelTime } from "./hotel-date";

/** One day's open and close times as `HH:MM` (24 hour), or null for a closed day. */
export interface DayHours {
  open: string;
  close: string;
}

/** The seven days, Sunday first. */
export type WeeklyHours = (DayHours | null)[];

/** Short English weekday names as Intl prints them, mapped to getDay() indexes. */
const WEEKDAY_INDEX: Record<string, number> = { Sun: 0, Mon: 1, Tue: 2, Wed: 3, Thu: 4, Fri: 5, Sat: 6 };

/** Minutes after midnight of an `HH:MM` text. */
export function minutesOf(hhmm: string): number {
  // Step 1: split the hours and minutes.
  const [h = 0, m = 0] = hhmm.split(":").map(Number);
  // Step 2: turn them into minutes.
  return h * 60 + m;
}

/**
 * True when a venue with [hours] takes orders at [instant]. No hours (null or
 * an empty week) means always open. A close time before the open time runs past midnight.
 */
export function isOpenAt(hours: WeeklyHours | null | undefined, instant: Date, timeZone: string = HOTEL_TIME_ZONE): boolean {
  // Step 1: no hours set means open at all times.
  if (!hours || hours.length !== 7) return true;
  // Step 2: find the hotel's weekday and clock time at this moment.
  const weekday = new Intl.DateTimeFormat("en-US", { timeZone, weekday: "short" }).format(instant);
  const day = hours[WEEKDAY_INDEX[weekday] ?? 0];
  // Step 3: a closed day is closed all day.
  if (!day) return false;
  // Step 4: compare the clock time with the open and close times.
  const now = minutesOf(hotelTime(instant, timeZone));
  const open = minutesOf(day.open);
  const close = minutesOf(day.close);
  if (open === close) return false;
  return close > open ? now >= open && now < close : now >= open || now < close;
}
