// Tests the file address the app and the web load pictures from: a banner or
// logo picture opens without a sign-in, and any other file still needs one.

import { describe, expect, it } from "vitest";
import { Hono } from "hono";
import { AppError, type ActorEnv } from "@igongo/core";
import type { FilesDeps } from "../src/application/files-deps";
import type { StoredFile } from "../src/domain/stored-file";
import { filesRouter } from "../src/presentation/files-router";

/** A stored file record with the fields the route reads. */
const record = (id: string, purpose: string, type: string): StoredFile =>
  ({ id, name: `${id}.bin`, type, size: 3, key: `${purpose}/${id}`, purpose, uploadedBy: "staff-1", uploaderName: "Staff", createdAt: new Date(), removedAt: null }) as StoredFile;

/** A router over two stored files: a banner picture and a fault photo. */
function app() {
  const files = new Map([
    ["banner-1", record("banner-1", "banner", "image/jpeg")],
    ["fault-1", record("fault-1", "faults-maintenance", "image/jpeg")],
  ]);
  const deps = {
    files: { get: async (id: string) => files.get(id) ?? null },
    blobs: { get: async () => ({ body: new Blob(["abc"]).stream() }) },
  } as unknown as FilesDeps;
  const router = new Hono<ActorEnv>().route("/api/files", filesRouter(() => deps));
  // Like the API, a refusal (AppError) becomes its own status, not a server error.
  router.onError((e, c) => (e instanceof AppError ? c.json({ error: e.code }, e.status as 404) : c.json({ error: "server" }, 500)));
  return router;
}

describe("GET /api/files/:id without a sign-in", () => {
  // A banner picture opens for anyone, so the guest app and the web can show it.
  it("serves a banner picture to a visitor", async () => {
    const res = await app().request("/api/files/banner-1");
    expect(res.status).toBe(200);
    expect(res.headers.get("content-type")).toBe("image/jpeg");
  });

  // A fault photo is staff data: a visitor is refused, as before.
  it("refuses a private photo to a visitor", async () => {
    const res = await app().request("/api/files/fault-1");
    expect(res.status).toBe(404);
  });
});
