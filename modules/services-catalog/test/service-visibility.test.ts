/** Guests see a service only when it is switched on and visible to clients. */

import { describe, expect, it } from "vitest";
import { isShownToClients } from "../src/domain/service-visibility";

describe("isShownToClients", () => {
  it("shows a service that is on and visible", () => {
    expect(isShownToClients({ active: true, visibleToClients: true })).toBe(true);
  });
  it("hides a switched-off service", () => {
    expect(isShownToClients({ active: false, visibleToClients: true })).toBe(false);
  });
  it("hides a service marked not visible to clients", () => {
    expect(isShownToClients({ active: true, visibleToClients: false })).toBe(false);
  });
});
