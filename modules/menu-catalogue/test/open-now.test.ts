// Tests the opening-hours check: Kampala time, the day's window, and temporary closures.

import { describe, expect, it } from "vitest";
import { DEFAULT_HOURS, type OutletSetting } from "../src/domain/menu-settings";
import { isOpenAt } from "../src/domain/open-now";

/** A venue open 08:00 to 22:00 every day, not closed for now. */
const base: OutletSetting = { key: "restaurant", name: "Restaurant", hours: DEFAULT_HOURS, temporarilyClosed: false, closedNote: "" };

/** A Kampala wall-clock moment as a Date: `iso` is the UTC instant to test. */
const at = (iso: string) => new Date(iso);

describe("isOpenAt", () => {
  // 2026-11-30 is a Monday. Kampala is UTC+3, so 10:00 Kampala is 07:00 UTC.
  it("is open inside the day's hours", () => {
    expect(isOpenAt(base, at("2026-11-30T07:00:00Z"))).toBe(true);
  });

  // 07:59 Kampala is before opening.
  it("is closed before opening", () => {
    expect(isOpenAt(base, at("2026-11-30T04:59:00Z"))).toBe(false);
  });

  // Closing time itself is already closed: 22:00 Kampala is 19:00 UTC.
  it("is closed at closing time", () => {
    expect(isOpenAt(base, at("2026-11-30T19:00:00Z"))).toBe(false);
  });

  // A temporary closure beats the hours.
  it("is closed while temporarily closed, even inside the hours", () => {
    expect(isOpenAt({ ...base, temporarilyClosed: true }, at("2026-11-30T07:00:00Z"))).toBe(false);
  });

  // A day marked closed stays shut all day: Monday closed, 10:00 Kampala Monday.
  it("is closed on a day marked closed", () => {
    const hours = DEFAULT_HOURS.map((h) => (h.day === 0 ? { ...h, closed: true } : h));
    expect(isOpenAt({ ...base, hours }, at("2026-11-30T07:00:00Z"))).toBe(false);
  });

  // Day numbers: Sunday 2026-11-29 is day 6; 10:00 Kampala Sunday is open with default hours.
  it("uses Monday as day 0, so Sunday reads day 6", () => {
    expect(isOpenAt(base, at("2026-11-29T07:00:00Z"))).toBe(true);
  });
});
