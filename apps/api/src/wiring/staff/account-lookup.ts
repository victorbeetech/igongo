/**
 * Gives HR Records a way to find a sign-in account by the person's ID, built
 * from Users & Login's account store. HR reads accounts only through this.
 */

import type { AccountLookup, LinkableAccount } from "@igongo/contracts/hr-records";
import type { DrizzleAccountStore } from "@igongo/users-login";

/** The parts of an account HR needs; null stays null. */
function linkable(a: { id: string; displayId: string; name: string; email: string } | null): LinkableAccount | null {
  return a ? { id: a.id, displayId: a.displayId, name: a.name, email: a.email } : null;
}

/** The lookup over [accounts]. */
export function accountLookup(accounts: DrizzleAccountStore): AccountLookup {
  return {
    byDisplayNumber: async (displayId) => linkable(await accounts.getByDisplayNumber(displayId)),
    byId: async (id) => linkable(await accounts.get(id)),
  };
}
