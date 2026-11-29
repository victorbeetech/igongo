/** The guest outlets list: an outlet is open only when not shut for now and inside its hours. */

import { describe, expect, it } from "vitest";
import { outletsView } from "../src/presentation/outlet-view";
import type { MenuSettings } from "../src/domain/menu-settings";

const hours = Array.from({ length: 7 }, () => ({ open: "07:00", close: "22:00" }));
const settings: MenuSettings = {
  outlets: [
    { key: "restaurant", name: "Main", hours, temporarilyClosed: false, closedNote: null },
    { key: "bar", name: "Pool bar", hours, temporarilyClosed: true, closedNote: "Closed for stocktake" },
    { key: "shop", name: "Shop" },
  ],
  clientOutlets: ["restaurant", "bar", "shop"],
  sections: [],
  tags: [],
  allergens: [],
};
const wednesdayMorning = new Date("2026-11-25T05:00:00Z"); // 08:00 hotel time

describe("outletsView open flag", () => {
  it("is open inside hours, shut when staff close it, and open when no hours are set", () => {
    const [main, bar, shop] = outletsView(settings, [], "https://api.example", wednesdayMorning);
    expect(main?.open).toBe(true);
    expect(bar?.open).toBe(false);
    expect(bar?.closedNote).toBe("Closed for stocktake");
    expect(shop?.open).toBe(true);
    expect(shop?.hours).toBeNull();
  });
});
