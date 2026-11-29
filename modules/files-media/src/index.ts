/**
 * Files & Media (module 11) of the Igongo API. The gateway imports only this
 * file. See modules/files-media/README.md.
 */

export type { FilesDeps } from "./application/files-deps";
export { DEFAULT_FILE_RULES, ruleBreak, type FileRules } from "./domain/file-rules";
export { DrizzleFileRepository } from "./infrastructure/db/drizzle-file-repository";
export { SettingsFileRulesStore } from "./infrastructure/db/settings-rules-store";
export { fileDirectory } from "./infrastructure/file-directory";
export { FILE_PERMISSIONS } from "./presentation/permissions";
export { filesRouter } from "./presentation/files-router";
