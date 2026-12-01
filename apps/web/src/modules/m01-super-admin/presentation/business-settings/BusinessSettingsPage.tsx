"use client";
// S01-06 Business settings (also S01-05 Hotel profile and S01-11 Global
// banner): the hotel's details, branding, regional formats and the guest home,
// each section saved on its own. The API checks every value before saving.

import { useState } from "react";
import { useSaveSection, useSettings } from "@/modules/m01-super-admin/data/consoleApi";
import { useGuestContentDoc } from "@/modules/m01-super-admin/data/guestContentApi";
import { HomeContentEditor } from "@/modules/m01-super-admin/presentation/home-content/HomeContentEditor";
import { ContentBannersEditor } from "@/modules/m01-super-admin/presentation/home-content/ContentBannersEditor";
import { LogoEditor } from "@/modules/m01-super-admin/presentation/home-content/LogoEditor";
import type { HomeSettings } from "@/modules/m01-super-admin/presentation/home-content/home-content-types";
import { LiveData } from "@/shared/api/LiveData";
import type { ScreenContext } from "@/shared/catalog/types";
import { PurposeText } from "@/shared/screens/parts/PurposeText";
import { Button } from "@/shared/ui/button/Button";
import { TextInput } from "@/shared/ui/field/TextInput";
import { SectionHeader } from "@/shared/ui/section/SectionHeader";
import { SwitchRow } from "@/shared/ui/switch/SwitchRow";

/** Readable names for each section. */
const TITLES: Record<string, string> = { hotel: "Hotel profile", branding: "Branding and banner", regional: "Time, money and formats", home: "Guest home" };

/** The settings page. */
export function BusinessSettingsPage({ screen }: { screen: ScreenContext }) {
  const settings = useSettings();
  // The home banners come from the guest app's own content document, the one guests read.
  const guestContent = useGuestContentDoc();
  return (
    <>
      <PurposeText text={screen.spec.purpose} />
      <LiveData query={settings} name={screen.spec.name}>
        {(d) => (
          <div className="grid gap-4 p-4">
            <LiveData query={guestContent} name="Home banners">
              {(doc) => (
                <>
                  <LogoEditor initial={doc} />
                  <ContentBannersEditor initial={doc} />
                </>
              )}
            </LiveData>
            {Object.entries(d)
              // The guest home holds lists, so it has its own editor; the other sections are flat fields. The old "content" section is not shown: the banners live in the guest content document.
              .filter(([name]) => name !== "content")
              .map(([name, values]) => (name === "home" ? <HomeContentEditor key={name} initial={values as unknown as HomeSettings} /> : <SectionForm key={name} name={name} initial={values} />))}
          </div>
        )}
      </LiveData>
    </>
  );
}

/** One section's fields and its Save button. Numbers stay numbers. */
function SectionForm({ name, initial }: { name: string; initial: Record<string, unknown> }) {
  const [values, setValues] = useState(initial);
  const save = useSaveSection();
  const label = (key: string) => key.replace(/([A-Z])/g, " $1").replace(/^./, (c) => c.toUpperCase());
  return (
    <section className="grid gap-3 rounded-md border border-line bg-surface p-3">
      <SectionHeader title={TITLES[name] ?? name} />
      <div className="grid gap-3 sm:grid-cols-2">
        {Object.entries(values).map(([key, value]) =>
          // A true/false setting (such as the Contact Us switch) gets a switch; everything else a text box.
          typeof initial[key] === "boolean" ? (
            <SwitchRow key={key} label={label(key)} on={Boolean(value)} onChange={(on) => setValues({ ...values, [key]: on })} />
          ) : (
            <TextInput key={key} label={label(key)} value={String(value ?? "")} onChange={(v) => setValues({ ...values, [key]: typeof initial[key] === "number" ? Number(v) : v })} />
          ),
        )}
      </div>
      <Button onClick={() => save.mutate({ section: name, values })} disabled={save.isPending}>Save {TITLES[name]?.toLowerCase() ?? name}</Button>
    </section>
  );
}
