/**
 * Services catalogue (admin-managed) of the Igongo API. The gateway imports
 * only this file. See modules/services-catalog/README.md.
 */

export { servicesModule } from "./domain/service-module";
export type { Service } from "./domain/service";
export { PAY_OPTIONS, type PayOption } from "./domain/pay-option";
export { isShownToClients } from "./domain/service-visibility";
export type { CatalogueDeps } from "./application/catalogue-deps";
export { DrizzleServiceCatalog } from "./infrastructure/db/drizzle-service-catalog";
export { servicesBookingDeps } from "./infrastructure/services-deps";
export { servicesRouter, type ServicesDeps } from "./presentation/services-router";
export { SERVICES_PERMISSIONS } from "./presentation/permissions";
