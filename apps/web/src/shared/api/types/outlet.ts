// An outlet that sells food, such as the main restaurant (modules/menu-catalogue).

import type { MenuPhoto } from "./menuPhoto";

/** One day's opening times as `HH:MM` (24 hour, hotel time). */
export interface DayHours {
  open: string;
  close: string;
}

export interface Outlet {
  key: string;
  name: string;
  /** Full address of the thumbnail the outlet card shows, or null. */
  photoUrl: string | null;
  /** Every photo of the outlet, in gallery order. */
  photos: MenuPhoto[];
  /** Seven days, Sunday first; a null day is closed. Null means no hours (always open). */
  hours: (DayHours | null)[] | null;
  /** Shut by staff right now, whatever the hours say. */
  temporarilyClosed: boolean;
  /** The note guests see while it is closed. */
  closedNote: string | null;
  /** True when the venue takes orders at this moment (not closed, and inside its hours). */
  open: boolean;
  /** A short line about the venue for guests, or null when none is written. */
  description: string | null;
}
