/** `BlobStore` in memory, for tests and local runs without R2. */

import type { BlobStore, StoredBytes } from "./blob-store";

/** A fresh empty store. Bytes live only as long as the process. */
export function memoryBlobStore(): BlobStore {
  // Key to the bytes and their media type.
  const items = new Map<string, StoredBytes>();
  return {
    /** Keeps the bytes under [key]. */
    async put(key, bytes, type) {
      items.set(key, { body: bytes, type });
    },
    /** The stored bytes, or null. */
    async get(key) {
      return items.get(key) ?? null;
    },
    /** Forgets the key. */
    async delete(key) {
      items.delete(key);
    },
  };
}
