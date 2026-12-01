/** Checks that a gallery's owner (a dish or an outlet) exists, and gives its name for the Audit Trail. */

import { AppError } from "@igongo/core";
import type { PhotoOwner } from "../domain/menu-photo";
import type { MenuDeps } from "./menu-deps";

/** The owner's display name. @throws AppError not_found when the dish or outlet is missing */
export async function ownerName(deps: MenuDeps, owner: PhotoOwner): Promise<string> {
  // Step 1: a dish is found by its ID.
  if (owner.kind === "item") {
    const item = await deps.items.byId(owner.key);
    if (!item) throw new AppError("not_found", "Menu item not found.");
    return item.name;
  }
  // Step 2: an outlet is found by its key in the outlets list.
  const outlet = (await deps.settings.read()).outlets.find((o) => o.key === owner.key);
  if (!outlet) throw new AppError("not_found", "Outlet not found.");
  return outlet.name;
}
