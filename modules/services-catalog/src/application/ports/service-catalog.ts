/** Where the services catalogue is kept. One table, shared with the booking kit's offerings. */

import type { Service } from "../../domain/service";

export interface ServiceCatalog {
  /** Every service, by sort order then name (staff view, hidden ones included). */
  list(): Promise<Service[]>;
  /** One service by id, or null. */
  byId(id: string): Promise<Service | null>;
  /** Insert or replace a service. */
  save(service: Service): Promise<void>;
  /** Delete a service for good. Returns false when no service had that id. */
  remove(id: string): Promise<boolean>;
}
