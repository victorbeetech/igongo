/**
 * Use cases that change the services catalogue (super admin): add, edit and
 * delete. Every change goes to the Audit Trail. Hiding a service is an edit
 * (active or visibleToClients off), so old bookings keep their service name.
 */

import { AppError, newId, recordChange } from "@igongo/core";
import type { Service } from "../../domain/service";
import type { CatalogueDeps } from "../catalogue-deps";

/** The fields the super admin fills in. Derived fields (id, photoUrl, updatedAt) are set here. */
export type ServiceFields = Omit<Service, "id" | "photoUrl" | "updatedAt">;

/** The service [id]. @throws AppError not_found */
async function serviceOf(deps: CatalogueDeps, id: string): Promise<Service> {
  const service = await deps.catalog.byId(id);
  if (!service) throw new AppError("not_found", "Service not found.");
  return service;
}

/**
 * Checks what the form cannot: a date window must not end before it starts.
 * @throws AppError bad_request
 */
function checkDates(service: Pick<Service, "dateFrom" | "dateTo">): void {
  if (service.dateFrom && service.dateTo && service.dateTo < service.dateFrom) throw new AppError("bad_request", "The last bookable day is before the first.");
}

/** Adds a service. The first photo becomes the cover (`photoUrl`) that the kit's lists show. */
export async function addService(deps: CatalogueDeps, fields: ServiceFields): Promise<Service> {
  checkDates(fields);
  const service: Service = { ...fields, id: newId("svc"), photoUrl: fields.photos[0] ?? null, updatedAt: deps.change.now };
  await deps.catalog.save(service);
  await recordChange(deps.change, { module: "services-catalog", action: "service.created", recordType: "service", recordId: service.id, summary: `Added ${service.name} (${service.price} UGX)` });
  return service;
}

/** Changes a service; only the fields sent are changed. @throws AppError not_found */
export async function editService(deps: CatalogueDeps, id: string, fields: Partial<ServiceFields>): Promise<Service> {
  const before = await serviceOf(deps, id);
  const service: Service = { ...before, ...fields, updatedAt: deps.change.now };
  checkDates(service);
  // The cover follows the photo list whenever the list changes.
  service.photoUrl = service.photos[0] ?? null;
  await deps.catalog.save(service);
  // Price and visibility changes are called out, because they matter in audits.
  const price = fields.price !== undefined && fields.price !== before.price ? ` (price ${before.price} to ${fields.price} UGX)` : "";
  const visibility = fields.active !== undefined && fields.active !== before.active ? (fields.active ? " (switched on)" : " (hidden)") : "";
  await recordChange(deps.change, { module: "services-catalog", action: "service.updated", recordType: "service", recordId: id, summary: `Changed ${service.name}${price}${visibility}` });
  return service;
}

/** Deletes a service for good (a demo or a service no longer offered). @throws AppError not_found */
export async function removeService(deps: CatalogueDeps, id: string): Promise<void> {
  const before = await serviceOf(deps, id);
  await deps.catalog.remove(id);
  await recordChange(deps.change, { module: "services-catalog", action: "service.deleted", recordType: "service", recordId: id, summary: `Deleted ${before.name}` });
}
