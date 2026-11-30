"use client";
// The card page at /tap/?qr=<card QR text>. It loads the holder's portal and
// shows the staff portal (bottom navigation) with no sign-in. Dead or revoked
// links show a clear message.

import { useState, useSyncExternalStore } from "react";
import { ApiError } from "@/shared/api/ApiError";
import { SpiralLoader } from "@/shared/ui/loader/SpiralLoader";
import { StateMessage } from "@/shared/ui/message/StateMessage";
import { usePortal } from "../data/portalApi";
import type { PortalTabKey } from "../domain/portalTabs";
import { PortalHome } from "./PortalHome";
import { PortalMe } from "./PortalMe";
import { PortalNotices } from "./PortalNotices";
import { PortalShell } from "./PortalShell";
import { PortalScan } from "./PortalScan";
import { PortalTasks } from "./PortalTasks";

/** Reads `qr` from the address in the browser; empty on the server. */
const subscribe = (notify: () => void) => {
  window.addEventListener("popstate", notify);
  return () => window.removeEventListener("popstate", notify);
};
const qrFromAddress = () => new URLSearchParams(window.location.search).get("qr") ?? "";

/** The portal page: loads the holder and shows the chosen tab. */
export function TapPage() {
  // The card code from the link; "" until the browser has read the address.
  const qr = useSyncExternalStore(subscribe, qrFromAddress, () => "");
  const portal = usePortal(qr);
  const [tab, setTab] = useState<PortalTabKey>("home");

  if (!qr) return <StateMessage icon={null} title="No card in this link" message="Tap your card again, or ask HR for a new card link." tone="error" />;
  if (portal.isPending) return <div className="flex min-h-dvh items-center justify-center"><SpiralLoader /></div>;
  if (portal.isError) return <PortalError error={portal.error} />;

  const data = portal.data;
  const title = data.holder.name;
  return (
    <PortalShell title={title} active={tab} onTab={setTab}>
      {tab === "home" && <PortalHome data={data} />}
      {tab === "tasks" && <PortalTasks />}
      {tab === "notice" && <PortalNotices notices={data.notices} />}
      {tab === "scan" && <PortalScan />}
      {tab === "me" && <PortalMe data={data} />}
    </PortalShell>
  );
}

/** The message for a link that cannot load: offline, or not in use. */
function PortalError({ error }: { error: unknown }) {
  if (error instanceof ApiError && error.status === 404) {
    return <StateMessage icon={null} title="This card is not in use" message="The link is not active. Ask HR to check the card." tone="error" />;
  }
  return <StateMessage icon={null} title="We couldn't open the portal" message="Check your connection and tap the card again." tone="warning" />;
}
