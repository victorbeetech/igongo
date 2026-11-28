/** `MenuSettingsStore` on the module's settings table (key `menu`). */

import { ModuleSettings, type Database } from "@igongo/core";
import type { MenuSettingsStore } from "../../application/ports/menu-settings-store";
import type { OutletRef } from "@igongo/contracts/menu-catalogue";
import { DEFAULT_HOURS, DEFAULT_MENU_SETTINGS, type MenuSettings, type OutletSetting } from "../../domain/menu-settings";
import { settings } from "./schema";

export class SettingsMenuStore implements MenuSettingsStore {
  private readonly store: ModuleSettings;

  constructor(db: Database) {
    this.store = new ModuleSettings(db, settings);
  }

  read(): Promise<MenuSettings> {
    // Saved before the lists and the opening hours existed: fill what is missing with the defaults.
    return this.store.read("menu", DEFAULT_MENU_SETTINGS).then((s) => ({
      ...DEFAULT_MENU_SETTINGS,
      ...s,
      outlets: (s.outlets as Array<Partial<OutletSetting> & OutletRef>).map((o) => ({
        ...o,
        hours: o.hours ?? DEFAULT_HOURS,
        temporarilyClosed: o.temporarilyClosed ?? false,
        closedNote: o.closedNote ?? "",
      })),
    }));
  }

  write(value: MenuSettings, by: string | null, now: Date): Promise<void> {
    return this.store.write("menu", value, by, now);
  }
}
