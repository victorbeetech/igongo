// The home banners editor (the hero carousel on the guest home). The super admin
// adds, changes, switches off and removes banners, then saves. Only the banners
// are edited here; the findings and trending lists in the same section are kept as they are.

import { useState } from "react";
import { useSaveSection } from "@/modules/m01-super-admin/data/consoleApi";
import { SectionHeader } from "@/shared/ui/section/SectionHeader";
import { Button } from "@/shared/ui/button/Button";
import { SwitchRow } from "@/shared/ui/switch/SwitchRow";
import { TextInput } from "@/shared/ui/field/TextInput";
import type { ContentBanner, ContentSettings } from "./home-content-types";

/** The most banners the API keeps. */
const MAX_BANNERS = 10;

/** The editor for the banners. [initial] is the whole content section as saved. */
export function ContentBannersEditor({ initial }: { initial: ContentSettings }) {
  // Step 1: a working copy of the banners; nothing reaches the API until Save.
  const [banners, setBanners] = useState(initial.banners);
  const save = useSaveSection();

  // Step 2: replace the banner at [index] with [next].
  const change = (index: number, next: ContentBanner) => setBanners(banners.map((b, i) => (i === index ? next : b)));

  // Step 3: add a blank banner with a new ID (the API needs a unique ID per banner).
  const add = () => setBanners([...banners, { id: `banner-${Date.now()}`, title: "", subtitle: "", imageFileId: "", screen: "", active: true }]);

  return (
    <section className="grid gap-4 rounded-md border border-line bg-surface p-3">
      <SectionHeader title="Home banners (hero)" />
      <p className="text-caption text-muted">These are the slides of the guest home carousel. A banner that is off, or has no title, does not show.</p>
      {banners.map((b, index) => (
        <div key={b.id} className="grid gap-3 rounded-md border border-line bg-surface-alt p-3">
          {/* Step 4: the heading, Remove, the on/off switch, then the fields. */}
          <div className="flex items-center justify-between gap-2">
            <span className="font-bold">{b.title || `Banner ${index + 1}`}</span>
            <Button variant="danger" onClick={() => setBanners(banners.filter((_, i) => i !== index))}>Remove</Button>
          </div>
          <SwitchRow label="Show this banner" on={b.active} onChange={(on) => change(index, { ...b, active: on })} />
          <div className="grid gap-3 sm:grid-cols-2">
            <TextInput label="Title" value={b.title} onChange={(v) => change(index, { ...b, title: v })} />
            <TextInput label="Subtitle" value={b.subtitle} onChange={(v) => change(index, { ...b, subtitle: v })} />
            <TextInput label="Screen ID the button opens (blank for the rooms)" value={b.screen} onChange={(v) => change(index, { ...b, screen: v.trim() })} />
            <TextInput label="Picture file ID (blank for none)" value={b.imageFileId} onChange={(v) => change(index, { ...b, imageFileId: v.trim() })} />
          </div>
        </div>
      ))}
      <Button variant="secondary" disabled={banners.length >= MAX_BANNERS} onClick={add}>
        Add banner ({banners.length} of {MAX_BANNERS})
      </Button>
      {/* Step 5: save the banners with the section's other lists as they are. */}
      <Button onClick={() => save.mutate({ section: "content", values: { ...initial, banners } })} disabled={save.isPending}>Save home banners</Button>
    </section>
  );
}
