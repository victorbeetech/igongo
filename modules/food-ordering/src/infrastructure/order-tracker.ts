/**
 * Food Ordering's `OrderTracker` contract, for Delivery & Riders: moves a food
 * order on with its delivery, and gives the guest's tracker the order's lines,
 * money, room and notes from the order's own copy.
 */

import type { OrderPaymentReader, OrderTrackDetails, OrderTracker } from "@igongo/contracts/food-ordering";
import { AppError } from "@igongo/core";
import type { OrderingDeps } from "../application/ordering-deps";
import { orderOf } from "../application/use-cases/change-order";
import { moveTo, toRef } from "../application/use-cases/order-status";

/**
 * The tracker for food orders. [payments] tells which method paid an order;
 * without it the tracker shows no "paid by" (null) rather than guessing.
 */
export function orderTracker(deps: OrderingDeps, payments?: OrderPaymentReader): OrderTracker {
  return {
    byId: async (id) => {
      const o = await deps.orders.byId(id);
      return o ? toRef(o) : null;
    },
    async advance(id, status) {
      const o = await orderOf(deps, id);
      // Riders only move deliveries: ready to on the way, on the way to delivered.
      const from = status === "on_the_way" ? "ready" : "on_the_way";
      if (o.type !== "delivery" || o.status !== from) throw new AppError("conflict", `Order is ${o.status.replace(/_/g, " ")}.`);
      await moveTo(deps, o, status);
    },
    async details(id): Promise<OrderTrackDetails | null> {
      // Step 1: the order itself; no order, no details.
      const o = await deps.orders.byId(id);
      if (!o) return null;
      // Step 2: who paid (the first succeeded method) and the receipt (the latest succeeded payment), if any.
      const paid = payments ? await payments.succeededPayments(id) : [];
      const paidBy = paid[0]?.method ?? null;
      const receiptId = paid.at(-1)?.id ?? null;
      // Step 3: the lines, the money and where it goes.
      return {
        lines: o.lines.map((l) => ({ name: l.name, quantity: l.quantity, lineTotal: l.lineTotal, options: l.options.map((x) => x.name) })),
        total: o.total,
        paid: o.paid,
        paidBy,
        room: o.deliverTo?.room ?? null,
        notes: o.notes,
        receiptId,
      };
    },
  };
}
