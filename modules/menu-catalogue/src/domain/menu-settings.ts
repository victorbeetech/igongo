/** The super admin's menu options (S61-01): the restaurants that sell food, and the fixed lists a meal picks from. */

import type { OutletRef } from "@igongo/contracts/menu-catalogue";

export interface MenuSettings {
  outlets: OutletRef[];
  /** Which outlets show in the client view. */
  clientOutlets: string[];
  /** The meal sections a meal can be put in, such as Grills or Desserts. The meal form shows them as a drop-down. */
  sections: string[];
  /** The tags a meal can carry, such as Vegetarian. The meal form shows them as tick boxes. */
  tags: string[];
  /** The allergens a meal can list, such as Nuts. The meal form shows them as tick boxes. */
  allergens: string[];
}

/** Starts empty: the hotel names its own outlets. */
export const DEFAULT_MENU_SETTINGS: MenuSettings = { outlets: [], clientOutlets: [], sections: [], tags: [], allergens: [] };
