// The small security line at the foot of the two-step card. It states only what
// is true for this portal: it is protected and the connection is encrypted.

import { Shield } from "lucide-react";

/** The "Protected by Igongo" strip shown under the form. */
export function TwoStepSecurityStrip() {
  return (
    <div className="mt-2 flex w-full items-center justify-center gap-2 rounded-md border border-line bg-surface-alt px-4 py-3 text-caption text-muted">
      <Shield size={16} aria-hidden="true" className="shrink-0 text-primary-text" />
      <span>Protected by Igongo Royal Security · Encrypted connection</span>
    </div>
  );
}
