/** `BlobStore` on a Cloudflare R2 bucket (binding `FILES`). */

import type { BlobStore } from "./blob-store";

/**
 * The part of an R2 bucket this store uses. Written out here, not taken from
 * the Workers types, so every module can type-check this file without them.
 */
export interface R2BucketLike {
  put(key: string, value: Uint8Array<ArrayBuffer>, options?: { httpMetadata?: { contentType?: string } }): Promise<unknown>;
  get(key: string): Promise<{ body: ReadableStream; httpMetadata?: { contentType?: string } } | null>;
  delete(key: string): Promise<void>;
}

/** Wraps [bucket] so modules can save, read and delete files without knowing R2. */
export function r2BlobStore(bucket: R2BucketLike): BlobStore {
  return {
    /** Saves the bytes with their media type, so the file is served with the right type. */
    async put(key, bytes, type) {
      await bucket.put(key, bytes, { httpMetadata: { contentType: type } });
    },
    /** Reads the object; the type falls back to a generic binary type when R2 has none. */
    async get(key) {
      const obj = await bucket.get(key);
      return obj ? { body: obj.body, type: obj.httpMetadata?.contentType ?? "application/octet-stream" } : null;
    },
    /** Deletes the object; R2 ignores keys that do not exist. */
    async delete(key) {
      await bucket.delete(key);
    },
  };
}
