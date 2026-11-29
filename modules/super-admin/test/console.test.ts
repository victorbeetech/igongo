/** The Super Admin Console on PGlite with its real migrations. */

import { describe, expect, it } from "vitest";
import type { AuditEntryInput } from "@igongo/contracts/audit-trail";
import { SecretBox, toBase64 } from "@igongo/core";
import { DrizzleConsoleStore, listModules, moduleSwitchReader, readSection, secretReader, setModuleState } from "../src";
import { PUBLIC_SECTIONS } from "../src/domain/settings-sections";
import { listSecrets, setSecret } from "../src/application/use-cases/secrets";
import { updateSection } from "../src/application/use-cases/settings";
import { freshDb } from "./helpers";

async function setup() {
  const { db, client } = await freshDb();
  const audit: AuditEntryInput[] = [];
  const ctx = { actorId: "admin", audit: { record: async (e: AuditEntryInput) => void audit.push(e) }, now: new Date() };
  return { store: new DrizzleConsoleStore(db), client, audit, ctx };
}

describe("module switches", () => {
  it("lists all 84 modules on, switches one off, and keeps core modules on", async () => {
    const { store, ctx, audit } = await setup();
    expect(await listModules(store)).toHaveLength(84);
    await setModuleState(store, ctx, "pool", { enabled: false, message: "Closed for cleaning" });
    expect(await moduleSwitchReader(store).stateOf("pool")).toMatchObject({ enabled: false, message: "Closed for cleaning" });
    await expect(setModuleState(store, ctx, "audit-trail", { enabled: false })).rejects.toThrow(/cannot be switched off/);
    expect(audit[0]?.action).toBe("module.disabled");
  });
});

describe("settings", () => {
  it("merges saved values over defaults and refuses bad values", async () => {
    const { store, ctx } = await setup();
    expect((await readSection(store, "regional"))["currency"]).toBe("UGX");
    await updateSection(store, ctx, "branding", { announcement: "Pool closed today" });
    expect((await readSection(store, "branding"))["announcement"]).toBe("Pool closed today");
    // The Bookings banner and the Resort Experiences cards start empty (no sample values stored).
    expect((await readSection(store, "branding"))["resortExperiences"]).toEqual([]);
    await expect(updateSection(store, ctx, "regional", { currency: "shillings" })).rejects.toThrow(/currency/);
  });

  it("stores home banners in the public content section and refuses a banner without a title", async () => {
    const { store, ctx } = await setup();
    expect((await readSection(store, "content"))["banners"]).toEqual([]);
    expect((await readSection(store, "content"))["findings"]).toEqual([]);
    const banner = { id: "b1", title: "Heritage Suite", subtitle: "Two nights", imageFileId: "", screen: "S67-01", active: true };
    await updateSection(store, ctx, "content", { banners: [banner], findings: [], trending: [] });
    expect((await readSection(store, "content"))["banners"]).toEqual([banner]);
    await expect(updateSection(store, ctx, "content", { banners: [{ ...banner, title: "" }], findings: [], trending: [] })).rejects.toThrow();
  });
});

describe("hotel contact details", () => {
  it("keeps the contact fields and the Contact Us switch, and starts them empty", async () => {
    const { store, ctx } = await setup();
    // Nothing is invented: phone, email and WhatsApp start empty, and the switch starts on.
    expect(await readSection(store, "hotel")).toMatchObject({ phone: "", email: "", whatsapp: "", hours: "", contactUsOn: true });
    await updateSection(store, ctx, "hotel", { phone: "+256 700 000 001", email: "front@example.com", whatsapp: "256700000002", hours: "24/7", contactUsOn: false });
    expect(await readSection(store, "hotel")).toMatchObject({ phone: "+256 700 000 001", hours: "24/7", contactUsOn: false });
  });

  it("refuses a contact switch that is not true or false", async () => {
    const { store, ctx } = await setup();
    await expect(updateSection(store, ctx, "hotel", { contactUsOn: "yes" })).rejects.toThrow(/contactUsOn/);
  });
});

describe("encrypted keys", () => {
  it("stores keys encrypted, lists only the last four, and reads them back on the server", async () => {
    const { store, ctx, client, audit } = await setup();
    const box = await SecretBox.fromBase64Key(toBase64(crypto.getRandomValues(new Uint8Array(32))));
    await setSecret(store, box, ctx, "google.client_secret", "GOCSPX-demo-1234");
    const raw = await client.query<{ sealed: string }>("select sealed from super_admin.secrets");
    expect(raw.rows[0]?.sealed).not.toContain("demo");
    const listed = (await listSecrets(store)).find((s) => s.key === "google.client_secret");
    expect(listed).toMatchObject({ isSet: true, lastFour: "1234" });
    expect(await secretReader(store, box).get("google.client_secret")).toBe("GOCSPX-demo-1234");
    expect(JSON.stringify(audit)).not.toContain("demo");
    await expect(setSecret(store, box, ctx, "Bad Key", "x")).rejects.toThrow(/provider.field/);
  });

  it("reads several keys at once: set keys come back decrypted, unset keys as null", async () => {
    const { store, ctx } = await setup();
    const box = await SecretBox.fromBase64Key(toBase64(crypto.getRandomValues(new Uint8Array(32))));
    await setSecret(store, box, ctx, "apple.team_id", "TEAM-DEMO-1");
    await setSecret(store, box, ctx, "apple.key_id", "KEY-DEMO-2");
    const got = await secretReader(store, box).getMany(["apple.team_id", "apple.key_id", "google.client_id"]);
    expect(got).toEqual({ "apple.team_id": "TEAM-DEMO-1", "apple.key_id": "KEY-DEMO-2", "google.client_id": null });
  });
});

describe("home content section", () => {
  it("starts with the five quick actions and no stories", async () => {
    const { store } = await setup();
    const home = await readSection(store, "home");
    expect(home["stories"]).toMatchObject({ enabled: true, items: [] });
    expect((home["quickActions"] as { items: unknown[] }).items).toHaveLength(5);
  });

  it("saves a story the super admin adds and refuses an unknown icon or a bad screen ID", async () => {
    const { store, ctx } = await setup();
    const home = await readSection(store, "home");
    const story = { enabled: true, title: "Sunrise walk", subtitle: "06:00", icon: "sunny", imageUrl: "" };
    await updateSection(store, ctx, "home", { ...home, stories: { enabled: true, items: [story] } });
    expect(((await readSection(store, "home"))["stories"] as { items: unknown[] }).items).toEqual([story]);
    const badIcon = { ...story, icon: "dragon" };
    await expect(updateSection(store, ctx, "home", { ...home, stories: { enabled: true, items: [badIcon] } })).rejects.toThrow(/icon/);
    const badScreen = { enabled: true, title: "Spa", subtitle: "", icon: "spa", screenId: "spa" };
    await expect(updateSection(store, ctx, "home", { ...home, quickActions: { enabled: true, items: [badScreen] } })).rejects.toThrow(/screenId/);
  });

  it("is listed as public so the guest app can read it before sign-in", () => {
    expect(PUBLIC_SECTIONS).toContain("home");
  });
});

describe("guest Wi-Fi", () => {
  it("saves the guest Wi-Fi network and password in the hotel profile, and refuses a password over 63 characters", async () => {
    const { store, ctx } = await setup();
    // Step 1: nothing is set by default, so the app hides the Wi-Fi line.
    expect(await readSection(store, "hotel")).toMatchObject({ wifiNetwork: "", wifiPassword: "" });
    // Step 2: the super admin saves a network and password, and they read back.
    await updateSection(store, ctx, "hotel", { wifiNetwork: "Igongo-Guest", wifiPassword: "welcome2026" });
    expect(await readSection(store, "hotel")).toMatchObject({ wifiNetwork: "Igongo-Guest", wifiPassword: "welcome2026" });
    // Step 3: a password longer than the WPA limit is refused.
    await expect(updateSection(store, ctx, "hotel", { wifiPassword: "x".repeat(64) })).rejects.toThrow(/wifiPassword/);
    // Step 4: the hotel section is public, so every guest's app reads the saved Wi-Fi from /public/settings.
    expect(PUBLIC_SECTIONS).toContain("hotel");
  });
});
