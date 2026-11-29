"use client";
// The app's logo card: the super admin uploads a logo picture, or removes it to go
// back to the built-in logo. The header, welcome and sign-in screens show the logo;
// the splash keeps the built-in one. Saves the whole guest content document, with
// every other list kept as it was saved.

import { useState } from "react";
import { useSaveGuestContent } from "@/modules/m01-super-admin/data/guestContentApi";
import type { GuestContentDoc } from "@/modules/m01-super-admin/presentation/home-content/guest-content-types";
import { fileUrl, uploadPhoto } from "@/shared/files/uploadPhoto";
import { Button } from "@/shared/ui/button/Button";
import { Card } from "@/shared/ui/card/Card";
import { SectionHeader } from "@/shared/ui/section/SectionHeader";
import { showToast } from "@/shared/ui/toast/toast";

/** The logo editor. [initial] is the guest content document as saved. */
export function LogoEditor({ initial }: { initial: GuestContentDoc }) {
  // Step 1: the logo address being edited; nothing reaches the API until Save.
  const [logoUrl, setLogoUrl] = useState<string | null>(initial.logoUrl);
  const [uploading, setUploading] = useState(false);
  const save = useSaveGuestContent();

  // Step 2: upload the chosen picture, then use its address as the logo.
  const pick = async (file: File | undefined) => {
    if (!file) return;
    setUploading(true);
    try {
      const id = await uploadPhoto(file, "logo");
      setLogoUrl(fileUrl(id));
    } catch (error) {
      showToast(`The logo did not upload. ${error instanceof Error ? error.message : ""}`);
    } finally {
      setUploading(false);
    }
  };

  return (
    <Card className="grid gap-3">
      <SectionHeader title="App logo" />
      <p className="text-caption text-muted">The logo shows in the app header, the welcome and the sign-in screens. Without one, the built-in logo shows.</p>
      {logoUrl ? (
        // The logo as it is saved; it is served by the API's own file address, not a Next image.
        // eslint-disable-next-line @next/next/no-img-element -- photos come from the API's own address, not a Next image
        <img src={logoUrl} alt="The app logo" className="h-16 w-auto object-contain" />
      ) : (
        <p className="text-caption">No logo set. The built-in logo shows.</p>
      )}
      <label className="grid gap-1">
        <span className="text-label font-bold">Logo picture (JPEG, PNG or WebP)</span>
        <input type="file" accept="image/jpeg,image/png,image/webp" disabled={uploading} onChange={(e) => void pick(e.target.files?.[0])} />
        {uploading && <span className="text-caption text-muted">Uploading…</span>}
      </label>
      <div className="flex flex-wrap gap-2">
        <Button variant="secondary" disabled={logoUrl === null || uploading} onClick={() => setLogoUrl(null)}>Use the built-in logo</Button>
        <Button onClick={() => save.mutate({ ...initial, logoUrl })} disabled={save.isPending || uploading || logoUrl === initial.logoUrl}>Save logo</Button>
      </div>
    </Card>
  );
}
