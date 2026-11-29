// Tests the delivery place's optional room number: it is kept when sent, and an older app without it still orders.

import { describe, expect, it } from "vitest";
import { cartBody } from "../src/presentation/request-schemas";

/** A one-dish cart to a delivery zone, with the given place. */
const cart = (deliverTo: unknown) => ({
  outlet: "main",
  type: "delivery",
  lines: [{ itemId: "item-1", quantity: 1 }],
  deliverTo,
});

describe("delivery place room number", () => {
  // A room number typed by the guest comes through the schema.
  it("keeps the room number", () => {
    const parsed = cartBody.parse(cart({ label: "Cottage 4", zone: "kakoba", lat: null, lng: null, room: "104" }));
    expect(parsed.deliverTo?.room).toBe("104");
  });

  // An app that sends no room number still parses (the field is optional).
  it("accepts a place without a room number", () => {
    const parsed = cartBody.parse(cart({ label: "Cottage 4", zone: "kakoba", lat: null, lng: null }));
    expect(parsed.deliverTo?.room).toBeUndefined();
  });

  // A room number longer than 20 characters is refused.
  it("refuses a room number longer than 20 characters", () => {
    expect(() => cartBody.parse(cart({ label: "Cottage 4", zone: "kakoba", lat: null, lng: null, room: "x".repeat(21) }))).toThrow();
  });
});
