/** The super admin's menu options (S61-01): the restaurants that sell food, and the fixed lists a meal picks from. */

import type { DayHours, OutletRef } from "@igongo/contracts/menu-catalogue";

/** A restaurant as the settings keep it: its name, its opening hours, and a temporary closure with the note guests see. */
export interface OutletSetting extends OutletRef {
  /** Seven days, Monday first. */
  hours: DayHours[];
  /** Closed right now, whatever the hours say (for example for a refit). */
  temporarilyClosed: boolean;
  /** Why it is closed, shown to guests. Empty when open. */
  closedNote: string;
}

export interface MenuSettings {
  outlets: OutletSetting[];
  /** Which outlets show in the client view. */
  clientOutlets: string[];
  /** The meal sections a meal can be put in, such as Grills or Desserts. The meal form shows them as a drop-down. */
  sections: string[];
  /** The tags a meal can carry, such as Vegetarian. The meal form shows them as tick boxes. */
  tags: string[];
  /** The allergens a meal can list, such as Nuts. The meal form shows them as tick boxes. */
  allergens: string[];
}

/** Opening hours a new restaurant starts with: open every day, 08:00 to 22:00. */
export const DEFAULT_HOURS: DayHours[] = [0, 1, 2, 3, 4, 5, 6].map((day) => ({ day, closed: false, open: "08:00", close: "22:00" }));

/** Starts empty: the hotel names its own outlets. */
export const DEFAULT_MENU_SETTINGS: MenuSettings = { outlets: [], clientOutlets: [], sections: [], tags: [], allergens: [] };
