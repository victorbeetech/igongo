/** Menus & Catalogue's `MenuReader` contract, for Food Ordering. */

import type { MenuReader } from "@igongo/contracts/menu-catalogue";
import type { ItemRepository } from "../application/ports/item-repository";
import type { MenuSettingsStore } from "../application/ports/menu-settings-store";
import { isAvailable } from "../domain/menu-item";
import { isOpenAt } from "../domain/open-now";

/** The reader, checking availability and opening hours at [now]. */
export function menuReader(items: ItemRepository, settings: MenuSettingsStore, now: Date): MenuReader {
  return {
    items: async (ids) =>
      (await items.byIds(ids)).map((i) => ({ itemId: i.id, outlet: i.outlet, name: i.name, price: i.price, prepMinutes: i.prepMinutes, available: isAvailable(i, now), options: i.options })),
    // Step 1: find the restaurant. Step 2: report its key, name and whether it is open now.
    outlet: async (key) => {
      const found = (await settings.read()).outlets.find((o) => o.key === key);
      return found ? { key: found.key, name: found.name, open: isOpenAt(found, now) } : null;
    },
  };
}
