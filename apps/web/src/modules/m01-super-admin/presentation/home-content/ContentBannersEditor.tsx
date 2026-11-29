"use client";
// The home banners editor: the slides of the guest app's hero carousel. The super
// admin adds, changes, switches off and removes banners, picks a picture from the
// computer (it is uploaded to storage), then saves. The rest of the guest content
// document is kept as it came.

import { useState } from "react";
import { useSaveGuestContent } from "@/modules/m01-super-admin/data/guestContentApi";
import type { GuestBanner, GuestContentDoc } from "@/modules/m01-super-admin/presentation/home-content/guest-content-types";
import { uploadPhoto, fileUrl } from "@/shared/files/uploadPhoto";
import { SectionHeader } from "@/shared/ui/section/SectionHeader";
import { Button } from "@/shared/ui/button/Button";
import { SwitchRow } from "@/shared/ui/switch/SwitchRow";
import { TextInput } from "@/shared/ui/field/TextInput";
import { showToast } from "@/shared/ui/toast/toast";

/** The most banners the carousel keeps in this editor. */
const MAX_BANNERS = 10;

/** A blank banner with a new ID (the API needs a unique ID per banner). */
const blankBanner = (): GuestBanner => ({ id: `banner-${Date.now()}`, active: true, sortOrder: 0, title: "", subtitle: null, imageUrl: null, linkTarget: null });

/** The editor for the banners. [initial] is the whole guest content document as saved. */
export function ContentBannersEditor({ initial }: { initial: GuestContentDoc }) {
  // Step 1: a working copy of the banners; nothing reaches the API until Save.
  const [banners, setBanners] = useState<GuestBanner[]>(initial.banners);
  const [uploading, setUploading] = useState<string | null>(null);
  const save = useSaveGuestContent();

  // Step 2: replace the banner at [index] with [next].
  const change = (index: number, next: GuestBanner) => setBanners(banners.map((b, i) => (i === index ? next : b)));

  // Step 3: upload the chosen picture for the banner at [index], then store its address on the banner.
  const pick = async (index: number, file: File | undefined) => {
    if (!file) return;
    const id = banners[index]?.id ?? "";
    setUploading(id);
    try {
      const fileId = await uploadPhoto(file, "banner");
      change(index, { ...banners[index]!, imageUrl: fileUrl(fileId) });
    } catch (error) {
      showToast(`The picture did not upload. ${error instanceof Error ? error.message : ""}`);
    } finally {
      setUploading(null);
    }
  };

  // Step 4: save the banners in their order, with every other list of the document as it is.
  const onSave = () => save.mutate({ ...initial, banners: banners.map((b, sortOrder) => ({ ...b, sortOrder })) });

  return (
    <section className="grid gap-4 rounded-md border border-line bg-surface p-3">
      <SectionHeader title="Home banners (hero)" />
      <p className="text-caption text-muted">These are the slides of the guest app&apos;s home carousel. A banner that is off, or has no title, does not show.</p>
      {banners.map((b, index) => (
        <div key={b.id} className="grid gap-3 rounded-md border border-line bg-surface-alt p-3">
          {/* Step 5: the heading, Remove, the on/off switch, the picture, then the fields. */}
          <div className="flex items-center justify-between gap-2">
            <span className="font-bold">{b.title || `Banner ${index + 1}`}</span>
            <Button variant="danger" onClick={() => setBanners(banners.filter((_, i) => i !== index))}>Remove</Button>
          </div>
          <SwitchRow label="Show this banner" on={b.active} onChange={(on) => change(index, { ...b, active: on })} />
          <label className="grid gap-1">
            <span className="text-label font-bold">Picture (JPEG, PNG or WebP)</span>
            <input type="file" accept="image/jpeg,image/png,image/webp" disabled={uploading === b.id} onChange={(e) => void pick(index, e.target.files?.[0])} />
            {uploading === b.id && <span className="text-caption text-muted">Uploading…</span>}
            {b.imageUrl && <span className="text-caption text-muted">A picture is set for this banner.</span>}
          </label>
          <div className="grid gap-3 sm:grid-cols-2">
            <TextInput label="Title" value={b.title} onChange={(v) => change(index, { ...b, title: v })} />
            <TextInput label="Subtitle" value={b.subtitle ?? ""} onChange={(v) => change(index, { ...b, subtitle: v.trim() || null })} />
            <TextInput label="Where a tap goes (app route such as /food, or https link; blank for none)" value={b.linkTarget ?? ""} onChange={(v) => change(index, { ...b, linkTarget: v.trim() || null })} />
          </div>
        </div>
      ))}
      <Button variant="secondary" disabled={banners.length >= MAX_BANNERS} onClick={() => setBanners([...banners, blankBanner()])}>
        Add banner ({banners.length} of {MAX_BANNERS})
      </Button>
      <Button onClick={onSave} disabled={save.isPending || uploading !== null}>Save home banners</Button>
    </section>
  );
}
