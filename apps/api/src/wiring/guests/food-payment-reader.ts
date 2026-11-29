/** Reads the succeeded payments on a food order, for the guest's tracker (who paid, and the receipt). */

import type { OrderPaymentReader } from "@igongo/contracts/food-ordering";
import type { DrizzlePaymentRepository } from "@igongo/payments";

/** The succeeded payments on food orders, oldest first. */
export function foodPaymentReader(payments: DrizzlePaymentRepository): OrderPaymentReader {
  return {
    // Step 1: every payment on the order, as the payments module keeps them (oldest first).
    async succeededPayments(orderId) {
      const rows = await payments.forRecord("food-ordering", orderId);
      // Step 2: only money that actually came in counts as "paid by" and as a receipt.
      return rows.filter((p) => p.status === "succeeded").map((p) => ({ id: p.id, method: p.method }));
    },
  };
}
