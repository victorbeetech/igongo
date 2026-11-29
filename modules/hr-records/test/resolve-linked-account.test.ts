/**
 * Linking a staff record to an account by the person's ID: the ID finds the
 * account and fills in the name and email, a changed record keeps its details,
 * and an unknown or badly typed ID is refused.
 */

import type { AccountLookup, LinkableAccount } from "@igongo/contracts/hr-records";
import { describe, expect, it } from "vitest";
import { resolveLinkedAccount } from "../src/application/use-cases/resolve-linked-account";

const GINA: LinkableAccount = { id: "user_gina", displayId: "3200358037", name: "Gina Okello", email: "gina@example.com" };

/** An in-memory lookup holding only Gina. */
const accounts: AccountLookup = {
  byDisplayNumber: async (n) => (n === GINA.displayId ? GINA : null),
  byId: async (id) => (id === GINA.id ? GINA : null),
};

describe("resolveLinkedAccount", () => {
  it("finds the account by the person's ID and fills in name and email for a new record", async () => {
    expect(await resolveLinkedAccount(accounts, { accountNumber: "3200358037" }, { fillDetails: true })).toEqual({ userId: "user_gina", name: "Gina Okello", email: "gina@example.com" });
  });

  it("keeps the name and email HR already typed", async () => {
    const out = await resolveLinkedAccount(accounts, { accountNumber: "3200358037", name: "Gina O.", email: "work@example.com" }, { fillDetails: true });
    expect(out).toMatchObject({ userId: "user_gina", name: "Gina O.", email: "work@example.com" });
  });

  it("only links on a change, and never overwrites the details", async () => {
    expect(await resolveLinkedAccount(accounts, { accountNumber: "3200358037" }, { fillDetails: false })).toEqual({ userId: "user_gina" });
  });

  it("refuses an ID nobody has, and a badly typed one", async () => {
    await expect(resolveLinkedAccount(accounts, { accountNumber: "9999999999" }, { fillDetails: true })).rejects.toMatchObject({ code: "not_found" });
    await expect(resolveLinkedAccount(accounts, { accountNumber: "123" }, { fillDetails: true })).rejects.toMatchObject({ code: "bad_request" });
  });

  it("refuses an internal account ID that is not a real account, such as the profile ID typed in the wrong box", async () => {
    await expect(resolveLinkedAccount(accounts, { userId: "3200358037", name: "Gina" }, { fillDetails: true })).rejects.toMatchObject({ code: "not_found" });
    expect(await resolveLinkedAccount(accounts, { userId: "user_gina", name: "Gina" }, { fillDetails: true })).toMatchObject({ userId: "user_gina" });
  });

  it("leaves the input alone when no account is given", async () => {
    expect(await resolveLinkedAccount(accounts, { name: "Sam" }, { fillDetails: true })).toEqual({ name: "Sam" });
  });
});
