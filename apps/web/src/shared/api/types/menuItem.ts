// A menu item, as the Menus API returns it (modules/menu-catalogue).
// Shared because the menu pages (61) and the food ordering pages (62) both show it.

import type { MenuPhoto } from "./menuPhoto";
import type { OptionGroup } from "./optionGroup";

export interface MenuItem {
  id: string;
  outlet: string;
  section: string;
  name: string;
  description: string | null;
  price: number;
  prepMinutes: number;
  /** Kilocalories per portion, or null when the kitchen has not set it. */
  calories: number | null;
  /** How many people one portion serves, or null. */
  serves: number | null;
  /** The higher "was" price in shillings shown struck through, or null for no discount. */
  compareAtPrice: number | null;
  options: OptionGroup[];
  tags: string[];
  allergens: string[];
  /** The thumbnail the dish card shows (full address), or null. */
  photoUrl: string | null;
  /** Every photo of the dish, in gallery order. */
  photos: MenuPhoto[];
  active: boolean;
  visibleToClients: boolean;
  /** On sale and not out of stock today. */
  available: boolean;
}
