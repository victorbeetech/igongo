/**
 * @igongo/core: shared building blocks for every API module.
 * Modules import only from here, never from each other.
 */

export { hasPermission, permissionMatches } from "./access/permission-matches";
export { scopeOf } from "./access/scope-of";
export { scopeReaches, staffScope, type ScopeSelf, type StaffScope } from "./access/staff-scope";
export { HOTEL_TIME_ZONE, hotelDate, hotelTime } from "./time/hotel-date";
export { isOpenAt, minutesOf, type DayHours, type WeeklyHours } from "./time/opening-hours";
export { fromBase64, toBase64 } from "./crypto/base64";
export { memoryBlobStore } from "./blob/memory-blob-store";
export { r2BlobStore } from "./blob/r2-blob-store";
export type { BlobStore, StoredBytes } from "./blob/blob-store";
export { hashPassword, verifyPassword } from "./crypto/password-hasher";
export { SecretBox } from "./crypto/secret-box";
export { sha256Hex } from "./crypto/sha256-hex";
export type { Database } from "./db/database";
export { countByKey } from "./db/count-by-key";
export { nextRunningNumber } from "./db/next-running-number";
export { ModuleSettings, moduleSettingsTable, type ModuleSettingsTable } from "./db/module-settings";
export { AppError, type AppErrorCode } from "./errors/app-error";
export { newId } from "./ids/new-id";
export { recordOf } from "./data/record-of";
export { omitKey, omitKeys } from "./data/omit-key";
export { toCsv, type CsvCell } from "./data/to-csv";
export { normalizeUid } from "./nfc/normalize-uid";
export { createLogger, type Logger, type LogLevel } from "./logging/logger";
export type { ActorEnv, ActorVariables } from "./http/actor-env";
export { actorOf, can, canForOthers, isSuperAdmin, requirePermission, requireSignIn, requireStaffPermission, requireSuperAdmin } from "./http/guards";
export { recordChange, type ChangeContext, type ChangeEntry } from "./audit/change-context";
export { historyPage, type HistoryPage } from "./paging/history-page";
