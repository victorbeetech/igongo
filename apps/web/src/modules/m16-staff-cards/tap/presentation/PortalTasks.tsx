"use client";
// The Tasks tab. Tasks come from the Tasks module; until that feed is wired
// into this portal, the tab says so plainly instead of showing made-up items.

import { Card } from "@/shared/ui/card/Card";

/** Tasks tab placeholder that is honest about its state. */
export function PortalTasks() {
  return (
    <Card>
      <p className="text-label font-bold">Tasks are not connected yet</p>
      <p className="mt-1 text-body text-muted">Your task list will appear here once the Tasks feed is linked to this portal.</p>
    </Card>
  );
}
