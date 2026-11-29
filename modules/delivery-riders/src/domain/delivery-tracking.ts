/**
 * The delivery tracker (S66-10): what the guest sees while anything is on
 * its way to them, whatever it is (food, shop items, laundry, a parcel).
 * Built from the job and the rider's last location; the same shape for
 * every source, so one tracker screen serves them all.
 */

import type { OrderTrackDetails } from "@igongo/contracts/food-ordering";
import type { DeliveryJob, JobStatus } from "./delivery-job";
import type { RiderStatus } from "./rider-status";

/** The tracker's steps, in order. A failed job stops at the step it failed on. */
export const TRACK_STEPS = ["waiting", "assigned", "picked_up", "delivered"] as const;
export type TrackStep = (typeof TRACK_STEPS)[number];

/** One step of the tracker, done or not, with when it happened. */
export interface TrackPoint {
  step: TrackStep;
  done: boolean;
  at: string | null;
}

export interface TrackView {
  jobId: string;
  source: DeliveryJob["source"];
  /** The number people quote, such as `F-0042`. */
  reference: string;
  what: string | null;
  status: JobStatus;
  place: string;
  steps: TrackPoint[];
  riderName: string | null;
  /** The guest's 4-digit code, to give the rider at the door. */
  code: string;
  cashToCollect: number;
  /** The zone's usual minutes on the road. */
  minutes: number;
  /** When it should arrive (only once a rider has it), as an ISO time. */
  eta: string | null;
  /** The rider's last position, only while the guest's delivery is on the road. */
  rider: { lat: number | null; lng: number | null; at: string | null } | null;
  /** The rider's phone number from their staff profile, for the guest to call; null when the profile has none. */
  riderPhone: string | null;
  /** Where the delivery goes, when the place has a map point (for the transit map). */
  destination: { lat: number; lng: number } | null;
  failReason: string | null;
  /** The order's lines, money and room, for a food delivery; null for anything else. */
  order: OrderTrackDetails | null;
}

/** A job's step on the tracker: accepted counts as assigned. */
function stepOf(status: JobStatus): TrackStep {
  if (status === "accepted") return "assigned";
  if (status === "failed") return "picked_up";
  return status;
}

/** The tracker view of [job], with [where] the rider is (if known), [order] the food order's details (if any) and [riderPhone] the rider's number. */
export function trackingOf(job: DeliveryJob, where: RiderStatus | null, order: OrderTrackDetails | null = null, riderPhone: string | null = null): TrackView {
  const reached = TRACK_STEPS.indexOf(stepOf(job.status));
  const times: Record<TrackStep, Date | null> = { waiting: job.openedAt, assigned: job.assignedAt, picked_up: job.pickedUpAt, delivered: job.status === "delivered" ? job.finishedAt : null };
  const onRoad = job.status === "picked_up";
  // Arrival: the zone's travel time from pick-up (or from now while still at the kitchen).
  const from = job.pickedUpAt ?? job.assignedAt;
  return {
    jobId: job.id,
    source: job.source,
    reference: job.orderNumber,
    what: job.what,
    status: job.status,
    place: job.place.label,
    steps: TRACK_STEPS.map((step, i) => ({ step, done: i <= reached && !(job.status === "failed" && step === "picked_up" && !job.pickedUpAt), at: times[step]?.toISOString() ?? null })),
    riderName: job.riderName,
    code: job.code,
    cashToCollect: job.cashToCollect,
    minutes: job.minutes,
    eta: from && job.status !== "delivered" && job.status !== "failed" ? new Date(from.getTime() + job.minutes * 60_000).toISOString() : null,
    rider: where && onRoad ? { lat: where.lat, lng: where.lng, at: where.locationAt?.toISOString() ?? null } : null,
    failReason: job.failReason,
    order,
    riderPhone: job.riderUserId ? riderPhone : null,
    destination: job.place.lat != null && job.place.lng != null ? { lat: job.place.lat, lng: job.place.lng } : null,
  };
}
