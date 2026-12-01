/** `GuestContentStore` on the module's settings table (key `content`). */

import { ModuleSettings, type Database } from "@igongo/core";
import type { GuestContentStore } from "../../application/ports/guest-content-store";
import { EMPTY_GUEST_CONTENT, type GuestContent } from "../../domain/content";
import { settings } from "./schema";

/** The settings key the document is saved under. */
const KEY = "content";

export class SettingsGuestContentStore implements GuestContentStore {
  private readonly store: ModuleSettings;

  constructor(db: Database) {
    this.store = new ModuleSettings(db, settings);
  }

  /** Reads the document; anything not saved yet (a list, or the logo from before it existed) takes its empty value. */
  read(): Promise<GuestContent> {
    return this.store.read(KEY, EMPTY_GUEST_CONTENT).then((saved) => ({ ...EMPTY_GUEST_CONTENT, ...saved }));
  }

  /** Writes the whole document. */
  write(content: GuestContent, by: string | null, now: Date): Promise<void> {
    return this.store.write(KEY, content, by, now);
  }
}
