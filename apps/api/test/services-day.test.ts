/**
 * The admin-managed services catalogue, end to end on PGlite: the super admin
 * adds a service, the guest list shows it, hiding removes it from guests,
 * deleting removes it for good, and a guest can book a service that exists.
 */

import { describe, expect, it } from "vitest";
import { testApi } from "./helpers";

/** A service body with every required field, overridden per test. */
const service = (over: Record<string, unknown> = {}) => ({
  kind: "slot",
  name: "Herbal massage",
  description: "Ankole herbal therapy",
  category: "Wellness",
  iconKey: "spa",
  photos: ["https://cdn.example.com/a.jpg"],
  price: 80000,
  capacity: 4,
  slots: ["10:00", "14:00"],
  payOptions: ["now", "arrival"],
  ...over,
});

describe("services catalogue", () => {
  it("shows a service to guests only once the super admin adds it, and removes it when hidden or deleted", async () => {
    const t = await testApi();
    const owner = await t.owner();
    const guest = t.phone();

    // The hotel's own services are seeded; the hidden Safari is not shown to guests.
    const seeded = (await guest("GET", "/api/services/catalog")).body["items"] as Array<{ name: string }>;
    expect(seeded.length).toBe(8);
    expect(seeded.map((s) => s.name)).not.toContain("Safari");

    // The super admin adds a service with its cover photo and the booking type.
    const added = await owner("POST", "/api/services/catalog", service());
    expect(added.status).toBe(201);
    const id = added.body["id"] as string;
    expect(added.body["photoUrl"]).toBe("https://cdn.example.com/a.jpg");

    // A guest sees it.
    const shown = (await guest("GET", "/api/services/catalog")).body["items"] as Array<{ name: string }>;
    expect(shown.map((s) => s.name)).toContain("Herbal massage");
    expect(shown.length).toBe(9);

    // Hidden: gone from the guest list and the guest cannot open it.
    expect((await owner("PATCH", `/api/services/catalog/${id}`, { visibleToClients: false })).status).toBe(200);
    const afterHide = (await guest("GET", "/api/services/catalog")).body["items"] as Array<{ name: string }>;
    expect(afterHide.map((s) => s.name)).not.toContain("Herbal massage");
    expect((await guest("GET", `/api/services/catalog/${id}`)).status).toBe(404);
    // Staff still see it with all=1, along with the hidden Safari.
    const staff = (await owner("GET", "/api/services/catalog?all=1")).body["items"] as Array<{ name: string }>;
    expect(staff.map((s) => s.name)).toEqual(expect.arrayContaining(["Herbal massage", "Safari"]));

    // Deleted: gone for good.
    expect((await owner("DELETE", `/api/services/catalog/${id}`)).status).toBe(200);
    expect((await owner("GET", `/api/services/catalog/${id}`)).status).toBe(404);
  });

  it("refuses a date window that ends before it starts and a service with no pay option", async () => {
    const t = await testApi();
    const owner = await t.owner();
    expect((await owner("POST", "/api/services/catalog", service({ dateFrom: "2026-12-31", dateTo: "2026-12-01" }))).status).toBe(400);
    expect((await owner("POST", "/api/services/catalog", service({ payOptions: [] }))).status).toBe(400);
  });

  it("lets a guest book an added service through the booking kit", async () => {
    const t = await testApi();
    const owner = await t.owner();
    const guest = t.phone();
    // A guest signs up in the app and gets the Guest role by themselves.
    expect((await guest("POST", "/api/auth/sign-up/email", { name: "Grace", email: "grace@example.com", password: "Grace pass 123" })).status).toBe(200);
    const added = await owner("POST", "/api/services/catalog", service({ kind: "slot", slots: ["10:00"] }));
    const id = added.body["id"] as string;
    const booked = await guest("POST", "/api/services/bookings", { offeringId: id, units: 1, date: "2026-12-05", slot: "10:00" });
    expect(booked.status).toBe(201);
    expect(booked.body["offeringName"]).toBe("Herbal massage");
  });
});
