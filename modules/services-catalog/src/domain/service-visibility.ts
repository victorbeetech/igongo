/** Whether guests see a service: it must be switched on and marked visible to clients. */

import type { Service } from "./service";

/** True when the guest app and the public list should show [service]. */
export function isShownToClients(service: Pick<Service, "active" | "visibleToClients">): boolean {
  return service.active && service.visibleToClients;
}
