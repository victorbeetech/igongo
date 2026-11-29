/** Everything the services catalogue's use cases need, given per request by the gateway. */

import type { ChangeContext } from "@igongo/core";
import type { ServiceCatalog } from "./ports/service-catalog";

export interface CatalogueDeps {
  catalog: ServiceCatalog;
  change: ChangeContext;
}
