"use client";
// The Staff ID card for one holder: the front and back as they will print,
// and the buttons to print the card, print on A4 and save each side as a PNG.
// Reads the real HR record and the card record; a card with no holder has no
// card to print, so it says so instead of showing an empty design.

import { useState } from "react";
import { LiveData } from "@/shared/api/LiveData";
import { Button } from "@/shared/ui/button/Button";
import { Card } from "@/shared/ui/card/Card";
import { useStaffRecord } from "@/modules/m16-staff-cards/data/staffRecordApi";
import { StaffIdCardSide } from "./StaffIdCardSide";
import { printA4, printCard, savePng } from "./staffIdCardExport";
import { staffIdCardData } from "./staffIdCardData";

/** The card's own facts the panel needs: its number, QR text and issue time. */
export interface StaffIdCardSource {
  cardNumber: string;
  qr: string;
  issuedAt: string | null;
}

/** The panel for [staffId]'s card. Shows nothing to print until someone holds the card. */
export function StaffIdCardPanel({ staffId, card }: { staffId: string | null; card: StaffIdCardSource }) {
  const record = useStaffRecord(staffId);
  // Step 1: no holder, so there is no card to print yet.
  if (!staffId) return <Card><p className="text-body text-muted">Give this card to a staff member to print their Staff ID card.</p></Card>;
  return (
    <LiveData query={record} name="Staff ID card">
      {(member) => <Body data={staffIdCardData(member, card)} />}
    </LiveData>
  );
}

/** The loaded card: the preview and the print and save buttons. */
function Body({ data }: { data: ReturnType<typeof staffIdCardData> }) {
  const [message, setMessage] = useState<string | null>(null);
  /** Runs one output; a blocked pop-up or a failed save says so. */
  const run = async (action: () => boolean | Promise<void>, failed: string) => {
    setMessage(null);
    try {
      const ok = await action();
      if (ok === false) setMessage("The print window was blocked. Allow pop-ups for this site and try again.");
    } catch {
      setMessage(failed);
    }
  };
  return (
    <Card>
      <h3 className="text-title font-bold">Staff ID card</h3>
      <p className="text-caption text-muted">Prints at real card size (CR80, 54 × 86 mm, in colour).</p>
      <div className="mt-3 grid grid-cols-2 gap-4 max-w-md">
        <figure><StaffIdCardSide side="front" data={data} /><figcaption className="text-caption text-muted">Front</figcaption></figure>
        <figure><StaffIdCardSide side="back" data={data} /><figcaption className="text-caption text-muted">Back</figcaption></figure>
      </div>
      <div className="mt-3 flex flex-wrap gap-2">
        <Button onClick={() => run(() => printCard(data), "The card could not be printed.")}>Print card</Button>
        <Button variant="secondary" onClick={() => run(() => printA4(data), "The sheet could not be printed.")}>Print on A4</Button>
        <Button variant="secondary" onClick={() => run(() => savePng(data, "front"), "The front could not be saved. A photo the browser blocks cannot be saved.")}>Save front</Button>
        <Button variant="secondary" onClick={() => run(() => savePng(data, "back"), "The back could not be saved. A photo the browser blocks cannot be saved.")}>Save back</Button>
      </div>
      {message && <p role="status" className="mt-2 text-caption text-error">{message}</p>}
    </Card>
  );
}
