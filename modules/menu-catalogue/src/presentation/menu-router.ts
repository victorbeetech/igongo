/**
 * Menus & Catalogue HTTP routes, mounted by the gateway at `/api/menu`.
 * The menu itself is public, so guests can browse before signing in.
 *
 *   GET    /menu/outlets            outlets in the client view (S62-01)
 *   GET    /menu/items?outlet&all   the menu (S61-01, S62-02); `all=1` for staff
 *   GET    /menu/items/:id          one item (S62-03)
 *   GET    /menu/search?q           global search: dishes and outlets the client view shows (S00-25)
 *   POST   /menu/items              add an item (S61-03)
 *   PATCH  /menu/items/:id          change an item (S61-03)
 *   POST   /menu/items/:id/stock    out of stock today, or back (S61-04)
 *   GET|PUT /menu/settings          outlets, each with its photos (S61-01); PUT is the super admin only
 *   POST   /menu/outlets            add a venue (super admin only)
 *   PATCH  /menu/outlets/:key       rename a venue or switch it on or off for guests (super admin only)
 *   DELETE /menu/outlets/:key       remove a venue with no dishes (super admin only)
 *   photo routes                    see photo-router.ts (galleries of dishes and outlets)
 */

import { zValidator } from "@hono/zod-validator";
import { actorOf, AppError, canForOthers, recordChange, requireStaffPermission, requireSuperAdmin, type ActorEnv } from "@igongo/core";
import { Hono, type Context } from "hono";
import type { MenuDeps } from "../application/menu-deps";
import { addItem, editItem, setInStock } from "../application/use-cases/save-item";
import { addOutlet, editOutlet, removeOutlet } from "../application/use-cases/save-outlet";
import { searchMenu } from "../application/use-cases/search-menu";
import { absoluteUrl } from "./gallery-view";
import { itemView } from "./item-view";
import { outletsView } from "./outlet-view";
import type { MenuSettings } from "../domain/menu-settings";
import { MENU_PERMISSIONS as P } from "./permissions";
import { photoRouter } from "./photo-router";
import { itemBody, itemPatch, itemsQuery, outletBody, outletPatch, searchQuery, settingsBody, stockBody } from "./request-schemas";

/** True when the caller (maybe nobody) is staff holding [permission] (guests hold menu view as `public`). */
function callerCan(c: Context<ActorEnv>, permission: string): boolean {
  const actor = c.get("actor");
  return !!actor && canForOthers(actor, permission);
}

/** The origin the request came in on, so photo addresses in replies are full. */
const originOf = (c: Context<ActorEnv>) => new URL(c.req.url).origin;

/** The outlets list as the screens show it: each outlet with its photos, from the settings and the gallery table. */
async function settingsView(d: MenuDeps, origin: string, outlets: MenuSettings) {
  const photos = await d.photos.forOwners("outlet", outlets.outlets.map((o) => o.key));
  // Keeps every saved field (the guest switches and the meal lists) and swaps in the outlets with their photos.
  return { ...outlets, outlets: outletsView(outlets, photos, origin, d.change.now) };
}

export function menuRouter(deps: (c: Context<ActorEnv>) => MenuDeps) {
  return new Hono<ActorEnv>()
    .get("/outlets", async (c) => {
      const d = deps(c);
      const s = await d.settings.read();
      const shown = callerCan(c, P.view) ? s : { ...s, outlets: s.outlets.filter((o) => s.clientOutlets.includes(o.key)) };
      return c.json({ items: (await settingsView(d, originOf(c), shown)).outlets });
    })
    .get("/items", zValidator("query", itemsQuery), async (c) => {
      const d = deps(c);
      const { outlet, all } = c.req.valid("query");
      const staff = all === "1" && callerCan(c, P.view);
      const s = await d.settings.read();
      // The client view: only switched-on, visible items of client outlets.
      const items = (await d.items.list(outlet ? { outlet } : {})).filter((i) => staff || (i.active && i.visibleToClients && s.clientOutlets.includes(i.outlet)));
      const photos = await d.photos.forOwners("item", items.map((i) => i.id));
      return c.json({ items: items.map((i) => itemView(i, photos.filter((p) => p.owner.key === i.id), d.change.now, originOf(c))) });
    })
    .get("/items/:id", async (c) => {
      const d = deps(c);
      const item = await d.items.byId(c.req.param("id"));
      if (!item || (!callerCan(c, P.view) && (!item.active || !item.visibleToClients))) throw new AppError("not_found", "Menu item not found.");
      return c.json(itemView(item, await d.photos.forOwner({ kind: "item", key: item.id }), d.change.now, originOf(c)));
    })
    // Global search: public like the menu itself, and it returns only what the client view shows.
    .get("/search", zValidator("query", searchQuery), async (c) => {
      const result = await searchMenu(deps(c), c.req.valid("query").q);
      const origin = originOf(c);
      return c.json({ ...result, items: result.items.map((i) => ({ ...i, photoUrl: absoluteUrl(origin, i.photoUrl) })) });
    })
    .post("/items", requireStaffPermission(P.create), zValidator("json", itemBody), async (c) => {
      const d = deps(c);
      return c.json(itemView(await addItem(d, c.req.valid("json")), [], d.change.now, originOf(c)), 201);
    })
    .patch("/items/:id", requireStaffPermission(P.edit), zValidator("json", itemPatch), async (c) => {
      const d = deps(c);
      const item = await editItem(d, c.req.param("id"), c.req.valid("json"));
      return c.json(itemView(item, await d.photos.forOwner({ kind: "item", key: item.id }), d.change.now, originOf(c)));
    })
    .post("/items/:id/stock", zValidator("json", stockBody), async (c) => {
      // The kitchen display's chefs may flip stock without menu edit rights.
      const actor = actorOf(c);
      if (![P.stock, P.kitchen, P.edit].some((p) => canForOthers(actor, p))) throw new AppError("permission_denied", `You need the permission ${P.stock}.`);
      const d = deps(c);
      const item = await setInStock(d, c.req.param("id"), c.req.valid("json").inStock);
      return c.json(itemView(item, await d.photos.forOwner({ kind: "item", key: item.id }), d.change.now, originOf(c)));
    })
    .get("/settings", async (c) => c.json(await settingsView(deps(c), originOf(c), await deps(c).settings.read())))
    // Venues: only the Super Admin may change them (checked by role, not only by permission).
    .post("/outlets", requireSuperAdmin(), zValidator("json", outletBody), async (c) => c.json(await addOutlet(deps(c), c.req.valid("json")), 201))
    .patch("/outlets/:key", requireSuperAdmin(), zValidator("json", outletPatch), async (c) => c.json(await editOutlet(deps(c), c.req.param("key"), c.req.valid("json"))))
    .delete("/outlets/:key", requireSuperAdmin(), async (c) => c.json(await removeOutlet(deps(c), c.req.param("key"))))
    .put("/settings", requireSuperAdmin(), zValidator("json", settingsBody), async (c) => {
      const d = deps(c);
      const value = c.req.valid("json");
      await d.settings.write(value, d.change.actorId, d.change.now);
      await recordChange(d.change, { module: "menu-catalogue", action: "menu.settings_changed", recordType: "settings", recordId: "menu", summary: `Outlets: ${value.outlets.map((o) => o.name).join(", ") || "none"}` });
      return c.json(await settingsView(d, originOf(c), value));
    })
    // The gallery routes: upload, delete, order and thumbnail of each item's photos.
    .route("/", photoRouter(deps));
}
