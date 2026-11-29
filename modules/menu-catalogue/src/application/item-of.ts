/** Reads one menu item for a use case, or fails with a clear "not found". */

import { AppError } from "@igongo/core";
import type { MenuItem } from "../domain/menu-item";
import type { MenuDeps } from "./menu-deps";

/** The item [id]. @throws AppError not_found */
export async function itemOf(deps: MenuDeps, id: string): Promise<MenuItem> {
  const item = await deps.items.byId(id);
  if (!item) throw new AppError("not_found", "Menu item not found.");
  return item;
}
