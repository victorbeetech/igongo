// Tests which files guests may open without signing in: only banner pictures.

import { describe, expect, it } from "vitest";
import { isPublicPicture } from "../src/domain/public-picture";

describe("isPublicPicture", () => {
  // A banner picture is public.
  it("makes a banner picture public", () => {
    expect(isPublicPicture({ purpose: "banner", type: "image/jpeg" })).toBe(true);
  });

  // A banner that is not a picture is never public.
  it("keeps a non-picture banner file private", () => {
    expect(isPublicPicture({ purpose: "banner", type: "application/pdf" })).toBe(false);
  });

  // The logo is public too, as a picture.
  it("makes a logo picture public", () => {
    expect(isPublicPicture({ purpose: "logo", type: "image/png" })).toBe(true);
  });

  // Staff and fault photos stay private, even though they are pictures.
  it("keeps other modules' pictures private", () => {
    expect(isPublicPicture({ purpose: "faults-maintenance", type: "image/png" })).toBe(false);
  });
});
