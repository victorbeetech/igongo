/**
 * The NFC tap hub: `POST /api/nfc/tap`, mounted by the staff routes.
 *
 * One tap, any chip. The phone sends the chip's UID and gets back what the
 * chip is:
 *   - `staff-card`: a hotel card, with its holder (staff number, name, role)
 *   - `wristband`:  an event wristband, with its number, status and event
 *   - `unknown`:    a chip the hotel has never registered
 *
 * The phone then offers the actions that kind of chip can take, and each
 * action calls its own module (clock at a station, claim a meal, open the
 * card). This hub only reads. It goes through the Staff Cards and Wristbands
 * ports and the HR directory contract, never their tables.
 */

import type { StaffDirectory, StaffRef } from "@igongo/contracts/hr-records";
import { AppError, normalizeUid, requirePermission, type ActorEnv } from "@igongo/core";
import { CARD_PERMISSIONS, type CardRepository } from "@igongo/staff-cards";
import type { BandRepository } from "@igongo/wristbands";
import { Hono, type Context } from "hono";

/** What the tap route needs, built per request by the gateway. */
export interface NfcTapDeps {
  cards: CardRepository;
  bands: BandRepository;
  staff: StaffDirectory;
}

/** Builds the tap router from the gateway's deps for each request. */
export function nfcTapRouter(deps: (c: Context<ActorEnv>) => NfcTapDeps) {
  return (
    new Hono<ActorEnv>()
      // Step 1: any tap needs a permission that sees cards. Gatekeepers, reception and security hold it.
      .post("/tap", requirePermission(CARD_PERMISSIONS.view), async (c) => {
        const d = deps(c);
        // Step 2: read the UID the phone sent (any form a reader gives), then tidy it the way every module stores it.
        const body = (await c.req.json().catch(() => null)) as { uid?: unknown } | null;
        if (typeof body?.uid !== "string") throw new AppError("bad_request", "Send the chip's uid.");
        const uid = normalizeUid(body.uid);

        // Step 3: a hotel card. Show its holder, if it has one.
        const card = await d.cards.byUid(uid);
        if (card) {
          const holder: StaffRef | null = card.staffId ? await d.staff.byId(card.staffId) : null;
          return c.json({
            kind: "staff-card",
            uid,
            card: { cardId: card.cardId, cardNumber: card.cardNumber, status: card.status, staffId: card.staffId },
            holder,
          });
        }

        // Step 4: an event wristband. Its status and event are enough for the door.
        const band = await d.bands.byUid(uid);
        if (band) {
          return c.json({
            kind: "wristband",
            uid,
            band: { bandNumber: band.bandNumber, status: band.status, eventKey: band.eventKey, eventName: band.eventName },
          });
        }

        // Step 5: nobody has registered this chip yet.
        return c.json({ kind: "unknown", uid });
      })
  );
}
