// Checks the venue description on the outlet patch: it is optional, may be cleared
// with null, and is limited to 160 letters. The patch also still needs one field.

import { describe, expect, it } from "vitest";
import { outletPatch } from "../src/presentation/request-schemas";

describe("outlet description", () => {
  it("accepts a short description and trims it", () => {
    const r = outletPatch.safeParse({ description: "  Fresh roasts and garden breakfasts  " });
    expect(r.success).toBe(true);
    if (r.success) expect(r.data.description).toBe("Fresh roasts and garden breakfasts");
  });

  it("accepts null to clear the description", () => {
    expect(outletPatch.safeParse({ description: null }).success).toBe(true);
  });

  it("refuses a description over 160 letters", () => {
    expect(outletPatch.safeParse({ description: "a".repeat(161) }).success).toBe(false);
  });

  it("counts a description alone as a change", () => {
    expect(outletPatch.safeParse({}).success).toBe(false);
  });
});
