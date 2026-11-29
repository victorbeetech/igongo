/**
 * Public contract of Food Ordering (module 62): orders as Delivery & Riders
 * sees them, and the only status changes another module may make.
 */

/** Every kind of order. Each can be switched on or off per outlet. */
export const ORDER_TYPES = ["delivery", "room_service", "dine_in", "takeaway", "pre_order"] as const;
export type OrderType = (typeof ORDER_TYPES)[number];

/** An order's life, in order. `cancelled` can happen before `on_the_way`. */
export const ORDER_STATUSES = ["awaiting_payment", "received", "preparing", "ready", "on_the_way", "delivered", "cancelled"] as const;
export type OrderStatus = (typeof ORDER_STATUSES)[number];

/** Where a delivery goes. */
export interface DeliveryPlace {
  /** The words the rider reads, such as "Cottage 4" or "Plot 12, Kakoba". */
  label: string;
  /** The delivery zone key (fees and times come from Delivery & Riders). */
  zone: string | null;
  lat: number | null;
  lng: number | null;
  /** The guest's room number for a delivery to a room, or null. The rider reads it with the place. */
  room?: string | null;
}

/** An order as other modules see it. */
export interface OrderRef {
  orderId: string;
  /** The number on the ticket, such as `F-0042`. */
  number: string;
  userId: string | null;
  customerName: string;
  customerPhone: string | null;
  outlet: string;
  type: OrderType;
  status: OrderStatus;
  total: number;
  paid: number;
  deliverTo: DeliveryPlace | null;
}

/** Reads orders and moves deliveries on. Built by the gateway from Food Ordering. */
export interface OrderTracker {
  byId(orderId: string): Promise<OrderRef | null>;
  /** The rider picked the order up, or handed it over. */
  advance(orderId: string, status: "on_the_way" | "delivered"): Promise<void>;
  /** What the guest's tracker shows of the order: lines, money, room and notes. Null when there is no such order. */
  details(orderId: string): Promise<OrderTrackDetails | null>;
}

/** One line on the guest's tracker: what was ordered and what it cost. */
export interface OrderTrackLine {
  name: string;
  quantity: number;
  /** The line's total in whole shillings (unit price with options, times the quantity). */
  lineTotal: number;
  /** The names of the options picked, such as "1kg". */
  options: string[];
}

/** The order as the guest's tracker shows it, all from the order's own copy. */
export interface OrderTrackDetails {
  lines: OrderTrackLine[];
  /** The order's total in whole shillings (VAT already included). */
  total: number;
  /** Already paid, in whole shillings. */
  paid: number;
  /** The payment method that paid it (the first succeeded one), or null when nothing is paid yet. */
  paidBy: string | null;
  /** The room the rider takes the order to, or null. */
  room: string | null;
  /** The guest's notes for the order, or null. */
  notes: string | null;
  /** The most recent succeeded payment on the order (its receipt), or null when nothing is paid yet. */
  receiptId: string | null;
}

/** One succeeded payment on an order, as the tracker needs it. */
export interface OrderPayment {
  /** The payment's ID, which opens its receipt. */
  id: string;
  /** The payment method's key, such as `mtn_momo`. */
  method: string;
}

/** Reads the succeeded payments on an order, for the tracker's "paid by" and receipt. */
export interface OrderPaymentReader {
  /** The succeeded payments on [orderId], oldest first. */
  succeededPayments(orderId: string): Promise<OrderPayment[]>;
}

/** Events this module emits. */
export const ORDER_EVENTS = {
  placed: "order.placed",
  ready: "order.ready",
  completed: "order.completed",
  cancelled: "order.cancelled",
} as const;
