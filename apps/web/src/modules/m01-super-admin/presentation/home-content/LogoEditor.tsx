"use client";
// The app's logo card: the super admin uploads a logo picture, or removes it to go
// back to the built-in logo. The header, welcome and sign-in screens show the logo;
// the splash keeps the built-in one. Saves the whole guest content document, with
// every other list kept as it was saved.

import { useState } from "react";
import { useSaveGuestContent } from "@/modules/m01-super-admin/data/guestContentApi";
import type { GuestContentDoc } from "@/modules/m01-super-admin/presentation/home-content/guest-content-types";
import { PictureField } from "@/shared/files/PictureField";
import { Button } from "@/shared/ui/button/Button";
import { Card } from "@/shared/ui/card/Card";
import { SectionHeader } from "@/shared/ui/section/SectionHeader";

/** The logo editor. [initial] is the guest content document as saved. */
export function LogoEditor({ initial }: { initial: GuestContentDoc }) {
  // Step 1: the logo address being edited, and whether a picture is uploading; nothing reaches the API until Save.
  const [logoUrl, setLogoUrl] = useState<string | null>(initial.logoUrl);
  const [uploading, setUploading] = useState(false);
  const save = useSaveGuestContent();

  return (
    <Card className="grid gap-3">
      <SectionHeader title="App logo" />
      <p className="text-caption text-muted">The logo shows in the app header, the welcome and the sign-in screens. Without one, the built-in logo shows.</p>
      {/* Step 2: upload, preview, progress, error and remove all live in the shared picture field. */}
      <PictureField label="Logo picture" purpose="logo" value={logoUrl} onChange={setLogoUrl} onBusyChange={setUploading} alt="The app logo" />
      <div className="flex flex-wrap gap-2">
        {/* Step 3: Save sends the whole document with the new logo; it is held while a picture uploads. */}
        <Button onClick={() => save.mutate({ ...initial, logoUrl })} disabled={save.isPending || uploading || logoUrl === initial.logoUrl}>
          Save logo
        </Button>
      </div>
    </Card>
  );
}
