/**
 * The public profile a stranger sees when they tap or scan a staff card.
 * It holds only what is printed on the card and whether the card is valid.
 * Contact details, pay, pay numbers and history are never included.
 */

import type { StaffRef } from "@igongo/contracts/hr-records";
import type { CardStatus } from "@igongo/contracts/staff-cards";
import type { Card } from "./card";

/** The public profile returned by `GET /cards/tap`. */
export interface TapProfile {
  /** Tells the page which kind of card this is. */
  kind: "staff";
  /** The number printed on the card, such as `C-00042`. */
  cardNumber: string;
  /** The card's life: unassigned, active, lost or revoked. */
  cardStatus: CardStatus;
  /** True only when the card is in use and its holder is an active staff member. */
  verified: boolean;
  /** The holder's name, or null while the card is in stock. */
  name: string | null;
  /** The staff number printed on the holder's card, such as `IGG-0042`. */
  staffNumber: string | null;
  /** The holder's job title. */
  jobTitle: string | null;
  /** The holder's department key, such as `kitchen`. */
  department: string | null;
  /** The holder's photo, or null when none is uploaded. */
  photoUrl: string | null;
}

/** Builds the public profile for [card] and its [holder] (null when in stock). */
export function tapProfileOf(card: Card, holder: StaffRef | null): TapProfile {
  // Step 1: a card is valid only while it is active and its holder is active too.
  const verified = card.status === "active" && holder?.status === "active";
  // Step 2: copy only the public fields; everything else stays on the server.
  return {
    kind: "staff",
    cardNumber: card.cardNumber,
    cardStatus: card.status,
    verified,
    name: holder?.name ?? null,
    staffNumber: holder?.staffNumber ?? null,
    jobTitle: holder?.jobTitle ?? null,
    department: holder?.department ?? null,
    photoUrl: holder?.photoUrl ?? null,
  };
}
