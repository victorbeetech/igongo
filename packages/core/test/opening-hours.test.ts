/** Opening hours: a venue is open only inside its hours, in hotel time (UTC+3). */

import { describe, expect, it } from "vitest";
import { isOpenAt, type WeeklyHours } from "../src/time/opening-hours";

// Monday to Sunday 07:00 to 22:00, Sunday closed (index 0 is Sunday).
const week: WeeklyHours = [null, ...Array.from({ length: 6 }, () => ({ open: "07:00", close: "22:00" }))];

describe("isOpenAt", () => {
  it("is always open when no hours are set", () => {
    expect(isOpenAt(null, new Date("2026-11-28T01:00:00Z"))).toBe(true);
    expect(isOpenAt([], new Date("2026-11-28T01:00:00Z"))).toBe(true);
  });

  it("is open inside the hours and shut outside them, in hotel time", () => {
    expect(isOpenAt(week, new Date("2026-11-25T05:00:00Z"))).toBe(true); // Wed 08:00 hotel time
    expect(isOpenAt(week, new Date("2026-11-25T02:00:00Z"))).toBe(false); // Wed 05:00 hotel time
    expect(isOpenAt(week, new Date("2026-11-25T19:30:00Z"))).toBe(false); // Wed 22:30 hotel time
  });

  it("is shut all day on a closed day", () => {
    expect(isOpenAt(week, new Date("2026-11-29T08:00:00Z"))).toBe(false); // Sunday 11:00 hotel time
  });

  it("handles hours that run past midnight", () => {
    const late: WeeklyHours = Array.from({ length: 7 }, () => ({ open: "18:00", close: "01:00" }));
    expect(isOpenAt(late, new Date("2026-11-25T20:30:00Z"))).toBe(true); // 23:30
    expect(isOpenAt(late, new Date("2026-11-25T21:30:00Z"))).toBe(true); // 00:30 hotel time, still open
    expect(isOpenAt(late, new Date("2026-11-25T23:30:00Z"))).toBe(false); // 02:30 hotel time, shut
    expect(isOpenAt(late, new Date("2026-11-25T12:00:00Z"))).toBe(false); // 15:00
  });
});
