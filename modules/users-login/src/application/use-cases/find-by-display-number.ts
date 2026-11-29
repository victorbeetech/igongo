/**
 * Use case: the super admin types a person's ID (from their profile, or read
 * from their staff card) and gets the account it belongs to. The ID is the
 * only key used: names and emails are never matched here, because two people
 * can share a name.
 */

import { AppError } from "@igongo/core";
import { isDisplayNumber } from "../../domain/display-number";
import type { AccountStore } from "../ports/account-store";
import type { AccountSummary } from "../../domain/account-summary";

/** Finds the account for [displayId]. Throws `bad_request` for a malformed ID and `not_found` when none has it. */
export async function findAccountByDisplayNumber(accounts: AccountStore, displayId: string): Promise<AccountSummary> {
  // Step 1: the ID must be 6 to 10 digits before it is looked up.
  if (!isDisplayNumber(displayId)) throw new AppError("bad_request", "An ID is 6 to 10 digits.");
  // Step 2: find the one account that holds this ID.
  const account = await accounts.getByDisplayNumber(displayId);
  if (!account) throw new AppError("not_found", "No one has this ID.");
  return account;
}
