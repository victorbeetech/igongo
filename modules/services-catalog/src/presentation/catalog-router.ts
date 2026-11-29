/**
 * The services catalogue's HTTP routes, mounted at `/api/services` beside the
 * booking routes. Guests see only what is switched on and visible; staff with
 * the permissions see everything.
 *
 *   GET    /catalog           the services list (guests); `all=1` for staff, hidden ones too
 *   GET    /catalog/:id       one service (guests see it only when shown to them)
 *   POST   /catalog           add a service (super admin)
 *   PATCH  /catalog/:id       change a service, hide or show it (super admin)
 *   DELETE /catalog/:id       delete a service for good (super admin)
 */

import { zValidator } from "@hono/zod-validator";
import { AppError, canForOthers, requireStaffPermission, type ActorEnv } from "@igongo/core";
import { Hono, type Context } from "hono";
import type { CatalogueDeps } from "../application/catalogue-deps";
import { addService, editService, removeService } from "../application/use-cases/save-service";
import { isShownToClients } from "../domain/service-visibility";
import { SERVICES_PERMISSIONS as P } from "./permissions";
import { catalogQuery, serviceBody, servicePatch } from "./request-schemas";

/** True when the caller holds [permission] as staff (guests never do). */
function callerCan(c: Context<ActorEnv>, permission: string): boolean {
  const actor = c.get("actor");
  return !!actor && canForOthers(actor, permission);
}

/** The catalogue routes, given the deps for one request. */
export function catalogRouter(deps: (c: Context<ActorEnv>) => CatalogueDeps) {
  return new Hono<ActorEnv>()
    // The guest list: switched-on, visible services only; staff with `all=1` get every row.
    .get("/catalog", zValidator("query", catalogQuery), async (c) => {
      const all = c.req.valid("query").all === "1" && callerCan(c, P.view);
      const list = await deps(c).catalog.list();
      return c.json({ items: all ? list : list.filter(isShownToClients) });
    })
    .get("/catalog/:id", async (c) => {
      const service = await deps(c).catalog.byId(c.req.param("id"));
      const staff = callerCan(c, P.view);
      if (!service || (!staff && !isShownToClients(service))) throw new AppError("not_found", "Service not found.");
      return c.json(service);
    })
    .post("/catalog", requireStaffPermission(P.offerings), zValidator("json", serviceBody), async (c) => c.json(await addService(deps(c), c.req.valid("json")), 201))
    .patch("/catalog/:id", requireStaffPermission(P.offerings), zValidator("json", servicePatch), async (c) => c.json(await editService(deps(c), c.req.param("id"), c.req.valid("json"))))
    // Deleting is for good; the Audit Trail keeps the record of it.
    .delete("/catalog/:id", requireStaffPermission(P.offerings), async (c) => {
      await removeService(deps(c), c.req.param("id"));
      return c.json({ deleted: true });
    });
}

