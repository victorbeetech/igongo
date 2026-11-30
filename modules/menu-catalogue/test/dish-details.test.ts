// Checks the dish detail fields (calories, serves, compare-at price): they are
// optional, default to null, and refuse impossible numbers.

import { describe, expect, it } from "vitest";
import { itemBody, itemPatch } from "../src/presentation/request-schemas";

const base = {
  outlet: "main",
  section: "Grill",
  name: "Fried beef",
  price: 20000,
  prepMinutes: 30,
};

describe("dish detail fields", () => {
  it("default to null when the kitchen has not set them", () => {
    const parsed = itemBody.parse(base);
    expect(parsed.calories).toBeNull();
    expect(parsed.serves).toBeNull();
    expect(parsed.compareAtPrice).toBeNull();
  });

  it("accept real values", () => {
    const parsed = itemBody.parse({ ...base, calories: 520, serves: 2, compareAtPrice: 28000 });
    expect(parsed).toMatchObject({ calories: 520, serves: 2, compareAtPrice: 28000 });
  });

  it("refuse a serving of zero people and negative calories", () => {
    expect(itemBody.safeParse({ ...base, serves: 0 }).success).toBe(false);
    expect(itemBody.safeParse({ ...base, calories: -1 }).success).toBe(false);
  });

  it("a patch can change one of them without touching the rest", () => {
    const parsed = itemPatch.parse({ serves: 4 });
    expect(parsed).toEqual({ serves: 4 });
  });
});
