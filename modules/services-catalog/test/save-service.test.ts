/**
 * The catalogue's use cases on an in-memory catalogue: add, edit (cover
 * follows the photos, hiding is recorded) and delete, each with an audit entry.
 */

import { describe, expect, it } from "vitest";
import type { CatalogueDeps } from "../src/application/catalogue-deps";
import type { ServiceCatalog } from "../src/application/ports/service-catalog";
import { addService, editService, removeService, type ServiceFields } from "../src/application/use-cases/save-service";
import type { Service } from "../src/domain/service";

/** A catalogue kept in a Map, for tests. */
function memoryCatalog(): ServiceCatalog & { rows: Map<string, Service> } {
  const rows = new Map<string, Service>();
  return {
    rows,
    list: async () => [...rows.values()],
    byId: async (id) => rows.get(id) ?? null,
    save: async (s) => void rows.set(s.id, s),
    remove: async (id) => rows.delete(id),
  };
}

/** Deps with a memory catalogue and an audit list that records what was written. */
function deps() {
  const audit: string[] = [];
  const catalog = memoryCatalog();
  const change: CatalogueDeps["change"] = {
    actorId: "user_admin",
    now: new Date("2026-11-29T10:00:00Z"),
    audit: { record: async (e) => void audit.push(e.action) } as CatalogueDeps["change"]["audit"],
  };
  return { deps: { catalog, change } satisfies CatalogueDeps, catalog, audit };
}

/** A complete set of fields for a spa treatment. */
const fields: ServiceFields = {
  kind: "slot",
  name: "Herbal massage",
  description: "Ankole herbal therapy",
  category: "Wellness",
  iconKey: "spa",
  photos: ["https://cdn.example.com/a.jpg", "https://cdn.example.com/b.jpg"],
  price: 80_000,
  capacity: 4,
  slots: ["10:00", "14:00"],
  onDate: null,
  dateFrom: "2026-12-01",
  dateTo: "2026-12-31",
  details: { duration: "60 min" },
  payOptions: ["now", "arrival"],
  active: true,
  visibleToClients: true,
  sortOrder: 1,
};

describe("services catalogue use cases", () => {
  it("adds a service with the first photo as its cover and records it", async () => {
    const { deps: d, catalog, audit } = deps();
    const service = await addService(d, fields);
    expect(service.photoUrl).toBe("https://cdn.example.com/a.jpg");
    expect(catalog.rows.get(service.id)?.name).toBe("Herbal massage");
    expect(audit).toEqual(["service.created"]);
  });

  it("refuses a date window that ends before it starts", async () => {
    const { deps: d } = deps();
    await expect(addService(d, { ...fields, dateFrom: "2026-12-31", dateTo: "2026-12-01" })).rejects.toMatchObject({ code: "bad_request" });
  });

  it("edits only the fields sent and moves the cover with the photos", async () => {
    const { deps: d, audit } = deps();
    const service = await addService(d, fields);
    const edited = await editService(d, service.id, { photos: ["https://cdn.example.com/c.jpg"], price: 90_000 });
    expect(edited.name).toBe("Herbal massage");
    expect(edited.photoUrl).toBe("https://cdn.example.com/c.jpg");
    expect(audit.at(-1)).toBe("service.updated");
  });

  it("hides a service by switching it off, without deleting it", async () => {
    const { deps: d, catalog } = deps();
    const service = await addService(d, fields);
    await editService(d, service.id, { active: false });
    expect(catalog.rows.get(service.id)?.active).toBe(false);
  });

  it("deletes a service for good and records it", async () => {
    const { deps: d, catalog, audit } = deps();
    const service = await addService(d, fields);
    await removeService(d, service.id);
    expect(catalog.rows.has(service.id)).toBe(false);
    expect(audit.at(-1)).toBe("service.deleted");
  });

  it("reports a missing service as not found", async () => {
    const { deps: d } = deps();
    await expect(editService(d, "svc_missing", { name: "x" })).rejects.toMatchObject({ code: "not_found" });
    await expect(removeService(d, "svc_missing")).rejects.toMatchObject({ code: "not_found" });
  });
});
