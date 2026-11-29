"use client";
// One picture field: a preview of the picture as it is saved, an Upload picture
// button that opens the computer's file picker, a spinner while the file uploads,
// a message when it is refused, and a Remove picture button. The caller keeps the
// address it is given and saves it with its own document.

import { useRef, useState } from "react";
import { ApiError } from "@/shared/api/ApiError";
import { Button } from "@/shared/ui/button/Button";
import { SpiralLoader } from "@/shared/ui/loader/SpiralLoader";
import { fileUrl, uploadPhoto } from "./uploadPhoto";

/** The picture types the API keeps as pictures. */
const PICTURE_TYPES = "image/jpeg,image/png,image/webp";

interface PictureFieldProps {
  /** The field's name, shown above it, such as "Logo picture". */
  label: string;
  /** The module purpose the file is stored under, such as `logo` or `banner`. */
  purpose: string;
  /** The picture's address as it is saved, or null for none. */
  value: string | null;
  /** Called with the new address after an upload, or null when the picture is removed. */
  onChange: (url: string | null) => void;
  /** Called with true when an upload starts and false when it ends, so the caller can hold its Save button. */
  onBusyChange?: (busy: boolean) => void;
  /** What the picture shows, for screen readers. */
  alt: string;
}

/** A picture field: preview, upload, progress, error and remove. */
export function PictureField({ label, purpose, value, onChange, onBusyChange, alt }: PictureFieldProps) {
  // Step 1: the upload state; the file input is kept out of sight and opened by the button.
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const input = useRef<HTMLInputElement>(null);

  // Step 2: set the busy state here and tell the caller.
  const setBusyState = (next: boolean) => {
    setBusy(next);
    onBusyChange?.(next);
  };

  // Step 3: upload the chosen file, then hand its address to the caller. A refused file leaves the old picture as it was.
  const pick = async (file: File | undefined) => {
    if (!file) return;
    setError(null);
    setBusyState(true);
    try {
      const id = await uploadPhoto(file, purpose);
      onChange(fileUrl(id));
    } catch (e) {
      setError(e instanceof ApiError ? e.message : "The picture could not be uploaded. Try again.");
    } finally {
      setBusyState(false);
    }
  };

  return (
    <div className="grid gap-2">
      <span className="text-label font-bold">{label}</span>
      <div className="flex flex-wrap items-center gap-3">
        {/* Step 4: the preview: the saved picture, or a box that says there is none yet. */}
        {value ? (
          // eslint-disable-next-line @next/next/no-img-element -- pictures come from the API's own address, not a Next image
          <img src={value} alt={alt} className="h-20 w-32 rounded-md border border-line bg-surface-alt object-cover" />
        ) : (
          <div className="flex h-20 w-32 items-center justify-center rounded-md border border-dashed border-line bg-surface-alt text-caption text-muted">No picture</div>
        )}
        <div className="flex flex-wrap gap-2">
          <Button variant="secondary" disabled={busy} onClick={() => input.current?.click()}>
            {value ? "Replace picture" : "Upload picture"}
          </Button>
          {value && (
            <Button variant="text" disabled={busy} onClick={() => onChange(null)}>
              Remove picture
            </Button>
          )}
        </div>
        <input
          ref={input}
          type="file"
          accept={PICTURE_TYPES}
          className="sr-only"
          aria-label={`${label}: choose a file`}
          onChange={(e) => {
            const file = e.target.files?.[0];
            e.target.value = "";
            void pick(file);
          }}
        />
      </div>
      {/* Step 5: progress while it uploads, and the error when it is refused. */}
      {busy && (
        <p role="status" className="flex items-center gap-2 text-caption text-muted">
          <SpiralLoader size={16} /> Uploading the picture…
        </p>
      )}
      {error && <p role="alert" className="text-caption text-error">{error}</p>}
      {!busy && <p className="text-caption text-muted">JPEG, PNG or WebP. Save to show it in the app.</p>}
    </div>
  );
}
