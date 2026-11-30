/** `MenuPhotoRepository` on Postgres, with Drizzle. */

import type { Database } from "@igongo/core";
import { and, asc, eq, inArray } from "drizzle-orm";
import type { MenuPhotoRepository } from "../../application/ports/menu-photo-repository";
import type { MenuPhoto, PhotoOwner, PhotoOwnerKind } from "../../domain/menu-photo";
import { menuPhotos } from "./schema";

/** Gallery order: by position, then by when the photo was added. */
const galleryOrder = [asc(menuPhotos.sortOrder), asc(menuPhotos.createdAt)];

/** Turns a database row into the domain photo. */
function fromRow(row: typeof menuPhotos.$inferSelect): MenuPhoto {
  return { id: row.id, owner: { kind: row.ownerKind as PhotoOwnerKind, key: row.ownerKey }, sortOrder: row.sortOrder, type: row.type, key: row.key, thumbnail: row.thumbnail, createdAt: row.createdAt };
}

export class DrizzleMenuPhotoRepository implements MenuPhotoRepository {
  constructor(private readonly db: Database) {}

  /** One photo by its ID, or null. */
  async byId(id: string): Promise<MenuPhoto | null> {
    const [row] = await this.db.select().from(menuPhotos).where(eq(menuPhotos.id, id));
    return row ? fromRow(row) : null;
  }

  /** The gallery of one owner. */
  async forOwner(owner: PhotoOwner): Promise<MenuPhoto[]> {
    const rows = await this.db
      .select()
      .from(menuPhotos)
      .where(and(eq(menuPhotos.ownerKind, owner.kind), eq(menuPhotos.ownerKey, owner.key)))
      .orderBy(...galleryOrder);
    return rows.map(fromRow);
  }

  /** The galleries of several owners of one kind; no keys asks nothing. */
  async forOwners(kind: PhotoOwnerKind, keys: string[]): Promise<MenuPhoto[]> {
    if (!keys.length) return [];
    const rows = await this.db
      .select()
      .from(menuPhotos)
      .where(and(eq(menuPhotos.ownerKind, kind), inArray(menuPhotos.ownerKey, keys)))
      .orderBy(...galleryOrder);
    return rows.map(fromRow);
  }

  /** Inserts the photo, or updates its position, bytes key and thumbnail flag when the ID is there. */
  async save(photo: MenuPhoto): Promise<void> {
    const row = { id: photo.id, ownerKind: photo.owner.kind, ownerKey: photo.owner.key, sortOrder: photo.sortOrder, type: photo.type, key: photo.key, thumbnail: photo.thumbnail, createdAt: photo.createdAt };
    await this.db
      .insert(menuPhotos)
      .values(row)
      .onConflictDoUpdate({ target: menuPhotos.id, set: { sortOrder: row.sortOrder, type: row.type, key: row.key, thumbnail: row.thumbnail } });
  }

  /** Removes the photo's details. */
  async delete(id: string): Promise<void> {
    await this.db.delete(menuPhotos).where(eq(menuPhotos.id, id));
  }

  /** Clears the thumbnail flag on the owner's photos, then sets it on [photoId]. */
  async setThumbnail(owner: PhotoOwner, photoId: string): Promise<void> {
    const mine = and(eq(menuPhotos.ownerKind, owner.kind), eq(menuPhotos.ownerKey, owner.key));
    await this.db.update(menuPhotos).set({ thumbnail: false }).where(mine);
    await this.db.update(menuPhotos).set({ thumbnail: true }).where(eq(menuPhotos.id, photoId));
  }
}
