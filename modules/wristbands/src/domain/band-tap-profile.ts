/**
 * The public profile a stranger sees when they tap or scan an event
 * wristband: the band's number, kind, event and whether it is currently
 * assigned. Nothing else is shown, and tapping does not log a scan.
 */

import type { BandStatus, Wristband } from "./wristband";

/** The public profile returned by `GET /wristbands/tap`. */
export interface BandTapProfile {
  /** Tells the page which kind of card this is. */
  kind: "wristband";
  /** The number printed on the band. */
  bandNumber: number;
  /** The band's kind, such as `event` or `pool`. */
  bandType: string;
  /** The band's status: in stock, assigned, missing or retired. */
  bandStatus: BandStatus;
  /** The event the band is assigned to, or null when none. */
  eventName: string | null;
  /** True only while the band is assigned to an event. */
  verified: boolean;
}

/** Builds the public profile for [band]. */
export function bandTapProfileOf(band: Wristband): BandTapProfile {
  return {
    kind: "wristband",
    bandNumber: band.bandNumber,
    bandType: band.bandType,
    bandStatus: band.status,
    eventName: band.eventName,
    verified: band.status === "assigned",
  };
}
