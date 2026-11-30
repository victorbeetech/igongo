"use client";
// The Home tab: the holder's name, job and department, card status, and the
// latest notices. Every figure comes from the portal's live data.

import type { PortalData } from "../data/portalApi";
import { CARD_WORDS, departmentLabel } from "../domain/portalTabs";
import { Card } from "@/shared/ui/card/Card";
import { StatusChip } from "@/shared/ui/chip/StatusChip";
import { PortalAvatar } from "./PortalAvatar";

/** Home: who this is, and the notices. */
export function PortalHome({ data }: { data: PortalData }) {
  const { holder, card, notices } = data;
  return (
    <div className="grid gap-4">
      <Card>
        <div className="flex items-center gap-4">
          <PortalAvatar name={holder.name} photoUrl={holder.photoUrl} />
          <div className="min-w-0">
            <p className="text-title font-bold">{holder.name}</p>
            <p className="text-body text-muted">{holder.jobTitle ?? "Staff"}</p>
            <p className="text-caption text-muted">{departmentLabel(holder.department)}</p>
          </div>
        </div>
        <div className="mt-3 flex flex-wrap items-center gap-2">
          <StatusChip status={CARD_WORDS[card.status] ?? card.status} />
          <span className="text-caption text-muted">Card {card.cardNumber}</span>
        </div>
      </Card>
      <h2 className="text-label font-bold">Latest notices</h2>
      {notices.length === 0 ? (
        <p className="text-body text-muted">No notices yet.</p>
      ) : (
        notices.slice(0, 3).map((n) => (
          <Card key={n.id}>
            <p className="text-label font-bold">{n.title}</p>
            <p className="mt-1 text-body text-muted">{n.body}</p>
          </Card>
        ))
      )}
    </div>
  );
}
