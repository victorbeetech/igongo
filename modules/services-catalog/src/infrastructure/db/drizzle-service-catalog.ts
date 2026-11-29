/** `ServiceCatalog` on Postgres, with Drizzle. */

import { omitKey, type Database } from "@igongo/core";
import { asc, eq } from "drizzle-orm";
import type { ServiceCatalog } from "../../application/ports/service-catalog";
import type { Service } from "../../domain/service";
import { services } from "./schema";

export class DrizzleServiceCatalog implements ServiceCatalog {
  constructor(private readonly db: Database) {}

  /** Every service, staff view: hidden ones are included. */
  list(): Promise<Service[]> {
    return this.db.select().from(services).orderBy(asc(services.sortOrder), asc(services.name));
  }

  /** One service by id, or null. */
  async byId(id: string): Promise<Service | null> {
    const [row] = await this.db.select().from(services).where(eq(services.id, id));
    return row ?? null;
  }

  /** Insert, or replace every field but the id when the row exists. */
  async save(service: Service): Promise<void> {
    await this.db.insert(services).values(service).onConflictDoUpdate({ target: services.id, set: omitKey(service, "id") });
  }

  /** Delete the row. True when a row was removed. */
  async remove(id: string): Promise<boolean> {
    const removed = await this.db.delete(services).where(eq(services.id, id)).returning({ id: services.id });
    return removed.length > 0;
  }
}
