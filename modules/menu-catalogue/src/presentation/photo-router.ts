/**
 * Gallery photo routes, mounted inside the menu router at `/api/menu`.
 * The same routes serve dish galleries (`/items/:id/photos`) and outlet
 * galleries (`/outlets/:key/photos`).
 *
 *   GET    /menu/photos/:photoId                              the photo itself (public, like the menu)
 *   POST   /menu/{items|outlets}/:key/photos                  add one photo (staff)
 *   DELETE /menu/{items|outlets}/:key/photos/:photoId         remove one photo (staff)
 *   PUT    /menu/{items|outlets}/:key/photos/order            set the gallery order (staff)
 *   POST   /menu/{items|outlets}/:key/photos/:photoId/thumbnail   make it the card's photo (staff)
 *
 * Every change answers with the whole gallery, so the screen can show it at once.
 */

import { zValidator } from "@hono/zod-validator";
import { actorOf, AppError, canForOthers, fromBase64, requireStaffPermission, type ActorEnv } from "@igongo/core";
import { Hono, type Context } from "hono";
import type { MenuPhotoRepository } from "../application/ports/menu-photo-repository";
import type { MenuDeps } from "../application/menu-deps";
import { addMenuPhoto } from "../application/use-cases/add-menu-photo";
import { removeMenuPhoto } from "../application/use-cases/remove-menu-photo";
import { reorderMenuPhotos } from "../application/use-cases/reorder-menu-photos";
import { setMenuThumbnail } from "../application/use-cases/set-menu-thumbnail";
import type { PhotoOwner, PhotoOwnerKind } from "../domain/menu-photo";
import { galleryView } from "./gallery-view";
import { MENU_PERMISSIONS as P } from "./permissions";
import { photoBody, photoOrderBody } from "./request-schemas";

/** The whole gallery of [owner] after a change, with full addresses. */
async function galleryReply(photos: MenuPhotoRepository, owner: PhotoOwner, origin: string) {
  return galleryView(await photos.forOwner(owner), origin);
}

/** The gallery routes for one kind of owner. [permission] is what staff need to change it. */
function ownerRoutes(kind: PhotoOwnerKind, permission: string, deps: (c: Context<ActorEnv>) => MenuDeps) {
  const origin = (c: Context<ActorEnv>) => new URL(c.req.url).origin;
  const ownerOf = (c: Context<ActorEnv>): PhotoOwner => ({ kind, key: c.req.param("key") as string });
  return new Hono<ActorEnv>()
    .post("/:key/photos", requireStaffPermission(permission), zValidator("json", photoBody), async (c) => {
      const d = deps(c);
      let bytes: Uint8Array<ArrayBuffer>;
      try {
        bytes = fromBase64(c.req.valid("json").data);
      } catch {
        throw new AppError("bad_request", "The photo data is not valid base64.");
      }
      await addMenuPhoto(d, ownerOf(c), bytes);
      return c.json(await galleryReply(d.photos, ownerOf(c), origin(c)), 201);
    })
    .delete("/:key/photos/:photoId", requireStaffPermission(permission), async (c) => {
      const d = deps(c);
      await removeMenuPhoto(d, ownerOf(c), c.req.param("photoId"));
      return c.json(await galleryReply(d.photos, ownerOf(c), origin(c)));
    })
    .put("/:key/photos/order", requireStaffPermission(permission), zValidator("json", photoOrderBody), async (c) => {
      const d = deps(c);
      await reorderMenuPhotos(d, ownerOf(c), c.req.valid("json").photoIds);
      return c.json(await galleryReply(d.photos, ownerOf(c), origin(c)));
    })
    .post("/:key/photos/:photoId/thumbnail", requireStaffPermission(permission), async (c) => {
      const d = deps(c);
      await setMenuThumbnail(d, ownerOf(c), c.req.param("photoId"));
      return c.json(await galleryReply(d.photos, ownerOf(c), origin(c)));
    });
}

/** The photo routes: the public photo itself, and the gallery routes for dishes and outlets. */
export function photoRouter(deps: (c: Context<ActorEnv>) => MenuDeps) {
  return new Hono<ActorEnv>()
    // Public: a photo is served like the menu itself, but a hidden dish's photo is not.
    .get("/photos/:photoId", async (c) => {
      const d = deps(c);
      const photo = await d.photos.byId(c.req.param("photoId"));
      const item = photo?.owner.kind === "item" ? await d.items.byId(photo.owner.key) : null;
      const staff = canForOthers(actorOf(c), P.view);
      // A dish's photo follows the dish's visibility; an outlet's follows the outlet's (client outlets only).
      const outletShown = photo?.owner.kind === "outlet" && (staff || (await d.settings.read()).clientOutlets.includes(photo.owner.key));
      const visible = !photo ? false : photo.owner.kind === "outlet" ? outletShown : !!item && (staff || (item.active && item.visibleToClients));
      if (!photo || !visible) throw new AppError("not_found", "Photo not found.");
      const blob = await d.blobs?.get(photo.key);
      if (!blob) throw new AppError("not_found", "Photo not found.");
      // Photos show inline and are cached for a day; nothing is sniffed or run.
      return new Response(blob.body, {
        headers: {
          "content-type": photo.type,
          "cache-control": "public, max-age=86400",
          "x-content-type-options": "nosniff",
          "content-security-policy": "default-src 'none'; sandbox",
        },
      });
    })
    .route("/items", ownerRoutes("item", P.edit, deps))
    .route("/outlets", ownerRoutes("outlet", P.settings, deps));
}
