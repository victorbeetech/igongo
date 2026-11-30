"use client";
// The Notice board tab: every notice for staff, pinned first, newest first.

import type { PortalNotice } from "../data/portalApi";
import { Card } from "@/shared/ui/card/Card";

/** Lists the notices, or says there are none. */
export function PortalNotices({ notices }: { notices: PortalNotice[] }) {
  if (notices.length === 0) return <p className="text-body text-muted">No notices have been posted yet.</p>;
  return (
    <div className="grid gap-3">
      {notices.map((n) => (
        <Card key={n.id}>
          <div className="flex items-start justify-between gap-2">
            <p className="text-label font-bold">{n.title}</p>
            {n.pinned && <span className="rounded-full bg-primary/12 px-2 py-0.5 text-caption font-bold text-primary-text">Pinned</span>}
          </div>
          <p className="mt-1 whitespace-pre-line text-body">{n.body}</p>
          <p className="mt-2 text-caption text-muted">
            {n.authorName} · {new Date(n.createdAt).toLocaleDateString([], { day: "numeric", month: "short", year: "numeric" })}
          </p>
        </Card>
      ))}
    </div>
  );
}
