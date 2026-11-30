"use client";
// The staff portal frame: a header with the holder's name, the active tab
// and the bottom navigation. The bottom bar is fixed and each tap target is 44px or more.

import type { ReactNode } from "react";
import { PORTAL_TABS, type PortalTabKey } from "../domain/portalTabs";

/** Draws [children] inside the frame, with the tabs along the bottom. */
export function PortalShell({ title, active, onTab, children }: { title: string; active: PortalTabKey; onTab: (key: PortalTabKey) => void; children: ReactNode }) {
  return (
    <div className="mx-auto flex min-h-dvh max-w-md flex-col bg-bg text-ink">
      <header className="sticky top-0 z-10 border-b border-line bg-surface px-4 py-3">
        <h1 className="text-title font-bold">{title}</h1>
      </header>
      <main className="flex-1 px-4 pb-24 pt-4">{children}</main>
      <nav aria-label="Staff portal" className="fixed inset-x-0 bottom-0 mx-auto flex max-w-md justify-around border-t border-line bg-surface">
        {PORTAL_TABS.map((tab) => {
          const on = tab.key === active;
          const Icon = tab.icon;
          return (
            <button key={tab.key} type="button" onClick={() => onTab(tab.key)} aria-current={on ? "page" : undefined} className={`flex min-h-14 min-w-14 flex-1 flex-col items-center justify-center gap-1 text-caption font-bold ${on ? "text-primary-text" : "text-muted"}`}>
              <Icon size={22} aria-hidden="true" />
              <span>{tab.label}</span>
            </button>
          );
        })}
      </nav>
    </div>
  );
}
