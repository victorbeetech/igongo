/** Galleries of dishes and outlets: the photo type rule, thumbnail rule, delete, and reorder. Uses in-memory stores. */

import { memoryBlobStore } from "@igongo/core";
import { describe, expect, it } from "vitest";
import type { MenuPhotoRepository } from "../src/application/ports/menu-photo-repository";
import type { ItemRepository } from "../src/application/ports/item-repository";
import type { MenuDeps } from "../src/application/menu-deps";
import { addMenuPhoto } from "../src/application/use-cases/add-menu-photo";
import { removeMenuPhoto } from "../src/application/use-cases/remove-menu-photo";
import { reorderMenuPhotos } from "../src/application/use-cases/reorder-menu-photos";
import { setMenuThumbnail } from "../src/application/use-cases/set-menu-thumbnail";
import type { MenuPhoto, PhotoOwner } from "../src/domain/menu-photo";
import type { MenuItem } from "../src/domain/menu-item";
import { sniffPhotoType } from "../src/domain/photo-bytes";

/** Smallest byte strings that start like each accepted type. */
const JPEG = new Uint8Array([0xff, 0xd8, 0xff, 0xe0, 0, 0, 0, 0]);
const PNG = new Uint8Array([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0, 0]);
const WEBP = new Uint8Array([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50]);

/** A dish with no photo yet. */
const item: MenuItem = { id: "itm_1", outlet: "main", section: "Grill", name: "Fried beef", description: null, price: 18000, prepMinutes: 40, calories: null, serves: null, compareAtPrice: null, options: [], tags: [], allergens: [], photoUrl: null, active: true, visibleToClients: true, outOfStockOn: null, sortOrder: 0, updatedAt: new Date() };
const dish: PhotoOwner = { kind: "item", key: item.id };
const outlet: PhotoOwner = { kind: "outlet", key: "main" };

/** Builds deps over in-memory repositories: one dish, and one outlet called "Main". */
function fakeDeps() {
  const items = new Map<string, MenuItem>([[item.id, item]]);
  const photos = new Map<string, MenuPhoto>();
  const itemRepo: ItemRepository = {
    byId: async (id) => items.get(id) ?? null,
    byIds: async (ids) => ids.flatMap((id) => items.get(id) ?? []),
    list: async () => [...items.values()],
    save: async (i) => void items.set(i.id, i),
  };
  const photoRepo: MenuPhotoRepository = {
    byId: async (id) => photos.get(id) ?? null,
    forOwner: async (o) => [...photos.values()].filter((p) => p.owner.kind === o.kind && p.owner.key === o.key).sort((a, b) => a.sortOrder - b.sortOrder),
    forOwners: async (kind, keys) => [...photos.values()].filter((p) => p.owner.kind === kind && keys.includes(p.owner.key)),
    save: async (p) => void photos.set(p.id, p),
    delete: async (id) => void photos.delete(id),
    setThumbnail: async (o, id) => {
      for (const p of photos.values()) if (p.owner.kind === o.kind && p.owner.key === o.key) photos.set(p.id, { ...p, thumbnail: p.id === id });
    },
  };
  const deps = {
    items: itemRepo,
    photos: photoRepo,
    blobs: memoryBlobStore(),
    settings: { read: async () => ({ outlets: [{ key: "main", name: "Main" }], clientOutlets: ["main"] }), write: async () => {} },
    change: { actorId: "usr_1", now: new Date("2026-11-28T10:00:00Z"), audit: { record: async () => {} } },
  } as unknown as MenuDeps;
  return { deps, photos };
}

describe("photo type check", () => {
  it("accepts JPEG, PNG and WebP by their first bytes", () => {
    expect(sniffPhotoType(JPEG)).toBe("image/jpeg");
    expect(sniffPhotoType(PNG)).toBe("image/png");
    expect(sniffPhotoType(WEBP)).toBe("image/webp");
  });

  it("refuses anything else", () => {
    expect(sniffPhotoType(new TextEncoder().encode("<html><script>x</script></html>"))).toBeNull();
    expect(sniffPhotoType(new Uint8Array([0x89, 0x50]))).toBeNull();
  });
});

describe("galleries of dishes and outlets", () => {
  it("makes the first photo the thumbnail, for dishes and outlets alike", async () => {
    const { deps } = fakeDeps();
    const a = await addMenuPhoto(deps, dish, JPEG);
    const b = await addMenuPhoto(deps, dish, PNG);
    const c = await addMenuPhoto(deps, outlet, WEBP);
    expect(a.thumbnail).toBe(true);
    expect(b.thumbnail).toBe(false);
    expect(c.thumbnail).toBe(true);
  });

  it("refuses a file that is not a photo, and leaves nothing behind", async () => {
    const { deps, photos } = fakeDeps();
    await expect(addMenuPhoto(deps, dish, new TextEncoder().encode("not a photo at all"))).rejects.toThrow("JPEG, PNG or WebP");
    expect(photos.size).toBe(0);
  });

  it("refuses an owner that does not exist", async () => {
    const { deps } = fakeDeps();
    await expect(addMenuPhoto(deps, { kind: "outlet", key: "nope" }, JPEG)).rejects.toThrow("Outlet not found");
  });

  it("moves the thumbnail to the first photo left when the thumbnail is deleted", async () => {
    const { deps, photos } = fakeDeps();
    const a = await addMenuPhoto(deps, dish, JPEG);
    const b = await addMenuPhoto(deps, dish, WEBP);
    await setMenuThumbnail(deps, dish, b.id);
    expect(photos.get(b.id)?.thumbnail).toBe(true);
    expect(photos.get(a.id)?.thumbnail).toBe(false);
    await removeMenuPhoto(deps, dish, b.id);
    expect(photos.get(a.id)?.thumbnail).toBe(true);
  });

  it("will not touch a photo that belongs to another owner", async () => {
    const { deps } = fakeDeps();
    const mine = await addMenuPhoto(deps, dish, JPEG);
    await expect(removeMenuPhoto(deps, outlet, mine.id)).rejects.toThrow("not found");
  });

  it("reorders only with the gallery's exact photo list", async () => {
    const { deps, photos } = fakeDeps();
    const a = await addMenuPhoto(deps, outlet, JPEG);
    const b = await addMenuPhoto(deps, outlet, PNG);
    await reorderMenuPhotos(deps, outlet, [b.id, a.id]);
    expect(photos.get(b.id)?.sortOrder).toBe(0);
    expect(photos.get(a.id)?.sortOrder).toBe(1);
    await expect(reorderMenuPhotos(deps, outlet, [a.id])).rejects.toThrow("does not match");
    await expect(reorderMenuPhotos(deps, outlet, [a.id, a.id])).rejects.toThrow("does not match");
  });
});
