"use client";
// The Me tab: the holder's details, the card's number and status, and a link to the guest view.

import Link from "next/link";
import type { PortalData } from "../data/portalApi";
import { CARD_WORDS, departmentLabel } from "../domain/portalTabs";
import { Card } from "@/shared/ui/card/Card";
import { PortalAvatar } from "./PortalAvatar";

/** Me: the person's details and the switch to the guest app. */
export function PortalMe({ data }: { data: PortalData }) {
  const { holder, card } = data;
  return (
    <div className="grid gap-4">
      <Card>
        <div className="flex flex-col items-center gap-3 text-center">
          <PortalAvatar name={holder.name} photoUrl={holder.photoUrl} size={96} />
          <p className="text-title font-bold">{holder.name}</p>
          <p className="text-body text-muted">{holder.jobTitle ?? "Staff"}</p>
        </div>
        <dl className="mt-4 grid grid-cols-2 gap-2 text-body">
          <dt className="text-muted">Staff number</dt>
          <dd className="font-bold">{holder.staffNumber}</dd>
          <dt className="text-muted">Department</dt>
          <dd className="font-bold">{departmentLabel(holder.department)}</dd>
          <dt className="text-muted">Card</dt>
          <dd className="font-bold">{card.cardNumber}</dd>
          <dt className="text-muted">Card status</dt>
          <dd className="font-bold">{CARD_WORDS[card.status] ?? card.status}</dd>
        </dl>
      </Card>
      <Link href="/" className="inline-flex min-h-11 items-center justify-center rounded-md border border-line px-4 text-label font-bold text-primary-text hover:bg-surface-alt">
        Switch to Guest App
      </Link>
    </div>
  );
}
