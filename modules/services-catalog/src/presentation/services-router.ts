/**
 * The services API at `/api/services`: the catalogue routes (`/catalog`) plus
 * the booking kit's routes (`/offerings`, `/bookings`, `/check-in`, `/rules`
 * and so on), which book, pay and check in every service the same way.
 */

import { bookingsRouter, type BookingsDeps } from "@igongo/bookings-kit";
import type { ActorEnv } from "@igongo/core";
import { Hono, type Context } from "hono";
import type { CatalogueDeps } from "../application/catalogue-deps";
import { servicesModule } from "../domain/service-module";
import { catalogRouter } from "./catalog-router";

/** Everything the services routes need for one request. */
export interface ServicesDeps {
  /** The catalogue's use cases (add, edit, delete, list). */
  catalogue: CatalogueDeps;
  /** The booking kit's deps on the same services table (book, pay, check in). */
  booking: BookingsDeps;
}

/** Mounts the catalogue and the booking kit under one router. */
export function servicesRouter(deps: (c: Context<ActorEnv>) => ServicesDeps) {
  return new Hono<ActorEnv>()
    .route("/", catalogRouter((c) => deps(c).catalogue))
    .route("/", bookingsRouter(servicesModule.key, (c) => deps(c).booking));
}
