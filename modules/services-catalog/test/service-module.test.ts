/** The services catalogue is one booking module that takes every booking kind. */

import { describe, expect, it } from "vitest";
import { servicesModule } from "../src/domain/service-module";

describe("services catalogue module", () => {
  it("is a booking module that takes every booking kind", () => {
    expect(servicesModule).toMatchObject({ key: "services", prefix: "SV", kinds: ["nights", "slot", "stock", "enquiry"] });
  });
});
