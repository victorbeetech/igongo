/**
 * Use case: work out which sign-in account a staff record is linked to, from
 * what HR typed. The person's ID (the 6 to 10 digits on their profile) is the
 * main key; the internal account ID still works but must be a real account.
 * The name and email are then filled in from the account, so HR never types
 * them for a person who already has one.
 */

import type { AccountLookup } from "@igongo/contracts/hr-records";
import { AppError } from "@igongo/core";

/** What HR typed: the person's ID, or an internal account ID, plus any details already filled in. */
export interface LinkInput {
  /** The 6 to 10 digit ID from the person's profile. */
  accountNumber?: string | undefined;
  /** An internal account ID (kept for older callers). */
  userId?: string | null | undefined;
  name?: string | undefined;
  email?: string | null | undefined;
}

/**
 * Returns the input with `userId` set to the real account, and `name` and
 * `email` taken from the account when HR left them empty (only when [options.fillDetails]). With neither an ID
 * nor an account ID the input comes back unchanged.
 * @throws AppError `not_found` when no account has the ID, `bad_request` for a malformed ID
 */
export async function resolveLinkedAccount<T extends LinkInput>(accounts: AccountLookup, input: T, options: { fillDetails: boolean }): Promise<Omit<T, "accountNumber">> {
  const { accountNumber, ...rest } = input;
  // 1. The person's ID is the main key.
  if (accountNumber !== undefined && accountNumber !== "") {
    if (!/^\d{6,10}$/.test(accountNumber)) throw new AppError("bad_request", "An ID is 6 to 10 digits.");
    const account = await accounts.byDisplayNumber(accountNumber);
    if (!account) throw new AppError("not_found", "No one has this ID. Ask the person to read it from their profile.");
    // 2. Filling name and email is for a new record; a change never overwrites what HR already has.
    if (!options.fillDetails) return { ...rest, userId: account.id };
    return { ...rest, userId: account.id, name: rest.name?.trim() ? rest.name : account.name, email: rest.email ?? account.email };
  }
  // 3. An internal account ID must be a real account, so a typo never links to nothing.
  if (rest.userId) {
    if (!(await accounts.byId(rest.userId))) throw new AppError("not_found", "No account has this ID. Use the person's ID from their profile.");
  }
  return rest;
}
