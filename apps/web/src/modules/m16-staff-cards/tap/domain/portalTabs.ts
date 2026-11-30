// The five tabs of the staff portal's bottom navigation, in order.
// Names and icons are from the Stitch staff designs (Home, Tasks, Notice, Scan, Me).

import { ClipboardList, Megaphone, House, ScanLine, UserRound, type LucideIcon } from "lucide-react";

/** The tab keys. */
export type PortalTabKey = "home" | "tasks" | "notice" | "scan" | "me";

/** One bottom-navigation tab. */
export interface PortalTab {
  key: PortalTabKey;
  label: string;
  icon: LucideIcon;
}

/** The tabs, left to right. */
export const PORTAL_TABS: PortalTab[] = [
  { key: "home", label: "Home", icon: House },
  { key: "tasks", label: "Tasks", icon: ClipboardList },
  { key: "notice", label: "Notice board", icon: Megaphone },
  { key: "scan", label: "Scan", icon: ScanLine },
  { key: "me", label: "Me", icon: UserRound },
];

/** Turns a department key such as `general-management` into "General management". */
export function departmentLabel(key: string | null): string {
  if (!key) return "No department";
  const words = key.replace(/[-_]/g, " ");
  return words.charAt(0).toUpperCase() + words.slice(1);
}

/** The card's status in plain words. */
export const CARD_WORDS: Record<string, string> = { unassigned: "In stock", active: "Active", lost: "Reported lost", revoked: "Revoked" };
