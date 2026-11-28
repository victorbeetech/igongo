// The branded frame for the two-step check: the Igongo logo on the page, then
// a card with the hut photo, a "Portal Auth" tag, a shield badge, the page's
// content and the security strip. Colours come from tokens, so Igongo red is
// the same in light and dark mode.

/* eslint-disable @next/next/no-img-element -- the hut photo is a static file in public/images */

import { ShieldCheck } from "lucide-react";
import type { ReactNode } from "react";
import { Logo } from "@/shared/ui/logo/Logo";
import { TwoStepSecurityStrip } from "./TwoStepSecurityStrip";

/** The two-step page frame around [children] (the title, the form and the links). */
export function TwoStepFrame({ children }: { children: ReactNode }) {
  return (
    <main className="flex min-h-dvh justify-center bg-page px-4 py-6">
      <div className="w-full max-w-md">
        {/* Step 1: the Igongo logo above the card. */}
        <div className="flex justify-center">
          <Logo shape="horizontal" height={44} />
        </div>

        {/* Step 2: the card, with the photo at the top. */}
        <div className="mt-5 overflow-hidden rounded-lg border border-line bg-surface shadow-md">
          {/* No overflow clip here: the shield badge hangs below the photo on purpose. The card itself clips the corners. */}
          <div className="relative h-44 bg-surface-alt">
            {/* The hut photo the owner supplied (in public/images). */}
            <img src="/images/auth-hut.jpg" alt="Igongo hotel hut" className="h-full w-full object-cover" />
            {/* A red wash over the photo, so the badges read clearly in both modes. */}
            <div className="absolute inset-0 bg-gradient-to-t from-primary/85 via-primary/30 to-primary/10" />
            {/* The "Portal Auth" tag in the top corner. */}
            <span className="absolute right-3 top-3 inline-flex items-center gap-1 rounded-full bg-surface/90 px-3 py-1 text-caption font-bold uppercase tracking-wider text-ink">
              <ShieldCheck size={14} aria-hidden="true" className="text-primary-text" />
              Portal Auth
            </span>
            {/* The shield badge, half over the photo and half on the card. */}
            <div className="absolute -bottom-7 left-1/2 grid size-14 -translate-x-1/2 place-items-center rounded-full bg-surface ring-4 ring-surface">
              <span className="grid size-11 place-items-center rounded-full bg-primary text-on-primary">
                <ShieldCheck size={24} aria-hidden="true" />
              </span>
            </div>
          </div>

          {/* Step 3: the page's own content, centred under the badge. */}
          <div className="flex flex-col items-center gap-4 px-6 pb-6 pt-10 text-center">
            {children}
            <TwoStepSecurityStrip />
          </div>
        </div>
      </div>
    </main>
  );
}
