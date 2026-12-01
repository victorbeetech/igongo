/**
 * Where uploaded file bytes are kept: Cloudflare R2 in production, memory in
 * tests and local runs. Shared by every module that stores photos or
 * documents (Files & Media, Menus & Catalogue), so none of them copies it.
 */

/** The bytes of one stored file and the media type they were saved with. */
export interface StoredBytes {
  body: ReadableStream | Uint8Array<ArrayBuffer>;
  type: string;
}

export interface BlobStore {
  /** Saves [bytes] under [key], replacing anything already there. */
  put(key: string, bytes: Uint8Array<ArrayBuffer>, type: string): Promise<void>;
  /** The bytes under [key], or null when missing. */
  get(key: string): Promise<StoredBytes | null>;
  /** Removes the bytes under [key]. A missing key is not an error. */
  delete(key: string): Promise<void>;
}
