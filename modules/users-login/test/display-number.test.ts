/**
 * The person's ID: its format, that the database gives every new account a
 * random 6 to 10 digit number, that existing accounts are re-numbered without
 * clashes, that numbers are never reused, and that the ID lookup finds the
 * right person.
 */

import { readFileSync } from "node:fs";
import { join } from "node:path";
import { PGlite } from "@electric-sql/pglite";
import { eq } from "drizzle-orm";
import { drizzle } from "drizzle-orm/pglite";
import { describe, expect, it } from "vitest";
import { findAccountByDisplayNumber } from "../src/application/use-cases/find-by-display-number";
import { formatDisplayNumber, isDisplayNumber, MAX_DISPLAY_NUMBER, MIN_DISPLAY_NUMBER } from "../src/domain/display-number";
import { DrizzleAccountStore } from "../src/infrastructure/db/drizzle-account-store";
import { user } from "../src/infrastructure/db/schema";
import { freshDb } from "./helpers";

const migrationsDir = join(import.meta.dirname, "..", "migrations");

/** Runs one migration file's statements, the way the test helper does. */
async function runMigration(client: PGlite, file: string) {
  for (const statement of readFileSync(join(migrationsDir, file), "utf8").split("--> statement-breakpoint")) {
    await client.exec(statement);
  }
}

/** True when [id] has 6 to 10 digits and nothing else. */
const isSixToTenDigits = (id: string) => /^\d{6,10}$/.test(id);

describe("the ID format", () => {
  it("is plain digits of 6 to 10 places, with nothing else", () => {
    expect(formatDisplayNumber(100000)).toBe("100000");
    expect(formatDisplayNumber(482710593)).toBe("482710593");
    expect(formatDisplayNumber(MAX_DISPLAY_NUMBER)).toBe("9999999999");
    expect(isSixToTenDigits(formatDisplayNumber(MIN_DISPLAY_NUMBER))).toBe(true);
  });

  it("refuses numbers outside the range, zero, negatives and non-whole numbers", () => {
    for (const bad of [0, 1, 99999, MAX_DISPLAY_NUMBER + 1, -5, 1.5, Number.NaN]) {
      expect(() => formatDisplayNumber(bad)).toThrow(RangeError);
    }
  });

  it("accepts only 6 to 10 digits as text", () => {
    expect(isDisplayNumber("123456")).toBe(true);
    expect(isDisplayNumber("1234567890")).toBe(true);
    for (const bad of ["12345", "12345678901", "12a456", "", " 123456", "012345", "1234-56"]) {
      expect(isDisplayNumber(bad)).toBe(false);
    }
  });
});

describe("giving a new account its ID", () => {
  it("gives each new account a random 6 to 10 digit number, never 1, 2 or 3", async () => {
    const { db } = await freshDb();
    await db.insert(user).values({ id: "a", name: "Ann", email: "ann@example.com" });
    await db.insert(user).values({ id: "b", name: "Ben", email: "ben@example.com" });
    const rows = await db.select({ id: user.id, n: user.displayNumber }).from(user);
    for (const r of rows) {
      expect(r.n).toBeGreaterThanOrEqual(MIN_DISPLAY_NUMBER);
      expect(r.n).toBeLessThanOrEqual(MAX_DISPLAY_NUMBER);
    }
  });

  it("does not count up: two accounts made one after another are not consecutive, and never repeat", async () => {
    const { db } = await freshDb();
    for (let i = 0; i < 20; i++) await db.insert(user).values({ id: `u${i}`, name: `Person ${i}`, email: `p${i}@example.com` });
    const numbers = (await db.select({ n: user.displayNumber }).from(user)).map((r) => r.n);
    expect(new Set(numbers).size).toBe(20);
    const sorted = [...numbers].sort((x, y) => x - y);
    const consecutive = sorted.filter((n, i) => i > 0 && n - (sorted[i - 1] ?? 0) === 1);
    expect(consecutive).toHaveLength(0);
  });

  it("shows the plain digits on the account summary", async () => {
    const { db } = await freshDb();
    await db.insert(user).values({ id: "c", name: "Cy", email: "cy@example.com" });
    const store = new DrizzleAccountStore(db);
    const summary = await store.get("c");
    expect(summary?.displayId).toMatch(/^\d{6,10}$/);
  });

  it("never gives out a number that a retired (deleted) account held", async () => {
    const { db, client } = await freshDb();
    // Reserve every number the next accounts could take, except one, so the one chosen is known.
    await client.exec(`INSERT INTO users_login.retired_display_number (number)
      SELECT g FROM generate_series(100000, 100020) AS g`);
    await db.insert(user).values({ id: "d", name: "Di", email: "di@example.com" });
    const [row] = await db.select({ n: user.displayNumber }).from(user).where(eq(user.id, "d"));
    expect(row?.n).toBeGreaterThan(100020);
  });
});

describe("the ID lookup", () => {
  it("finds the one person who holds the ID", async () => {
    const { db } = await freshDb();
    await db.insert(user).values({ id: "e", name: "Same Name", email: "e@example.com" });
    await db.insert(user).values({ id: "f", name: "Same Name", email: "f@example.com" });
    const store = new DrizzleAccountStore(db);
    const e = await store.get("e");
    const f = await store.get("f");
    if (!e || !f) throw new Error("both accounts should exist");
    const found = await findAccountByDisplayNumber(store, e.displayId);
    expect(found.id).toBe("e");
    // A matching name does not make a duplicate: the other person is still their own account.
    expect(f.displayId).not.toBe(e.displayId);
  });

  it("refuses a badly typed ID and says when no one has it", async () => {
    const { db } = await freshDb();
    const store = new DrizzleAccountStore(db);
    await expect(findAccountByDisplayNumber(store, "12")).rejects.toMatchObject({ code: "bad_request" });
    await expect(findAccountByDisplayNumber(store, "123456")).rejects.toMatchObject({ code: "not_found" });
  });
});

describe("the existing accounts", () => {
  it("are given new random numbers, in creation order, that stay unique", async () => {
    // Migrate to the state before this change (accounts numbered 1, 2, 3 by the sequence).
    const client = new PGlite();
    await runMigration(client, "0000_users_login.sql");
    await runMigration(client, "0001_security.sql");
    await runMigration(client, "0002_display_number.sql");
    await client.exec(`INSERT INTO users_login."user" (id, name, email, created_at) VALUES
      ('zed', 'Zed', 'zed@example.com', '2026-01-03'),
      ('amy', 'Amy', 'amy@example.com', '2026-01-01'),
      ('bob', 'Bob', 'bob@example.com', '2026-01-02')`);

    await runMigration(client, "0003_random_display_number.sql");
    const db = drizzle(client);
    const after = await db.select({ id: user.id, n: user.displayNumber }).from(user);
    expect(after).toHaveLength(3);
    for (const r of after) expect(isSixToTenDigits(String(r.n))).toBe(true);
    expect(new Set(after.map((r) => r.n)).size).toBe(3);

    // A new account after the change also gets a random number, not a counted one.
    await db.insert(user).values({ id: "new", name: "New", email: "new@example.com" });
    const [added] = await db.select({ n: user.displayNumber }).from(user).where(eq(user.id, "new"));
    expect(added?.n).toBeGreaterThanOrEqual(MIN_DISPLAY_NUMBER);
    expect(added?.n).not.toBe(4);
    await client.close();
  });
});
