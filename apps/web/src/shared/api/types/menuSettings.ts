// The restaurants (with their hours) and which restaurants guests can order from (S61-01).

import type { Outlet } from "./outlet";

/** One day of opening hours. `day` is 0 for Monday to 6 for Sunday; times are "HH:MM" Kampala time. */
export interface DayHours {
  day: number;
  closed: boolean;
  open: string;
  close: string;
}

/** A restaurant as the super admin's settings keep it: its opening hours and a temporary closure. */
export interface OutletSetting extends Outlet {
  /** Seven days, Monday first. */
  hours: DayHours[];
  /** Closed right now, whatever the hours say. */
  temporarilyClosed: boolean;
  /** Why it is closed, shown to guests. Empty when open. */
  closedNote: string;
  /** Open right now (hours and temporary closure, Kampala time), as the API reports it. */
  open: boolean;
}

export interface MenuSettings {
  outlets: OutletSetting[];
  clientOutlets: string[];
  /** The meal sections (such as Grills), the tags and the allergens a meal picks from. */
  sections: string[];
  tags: string[];
  allergens: string[];
}
