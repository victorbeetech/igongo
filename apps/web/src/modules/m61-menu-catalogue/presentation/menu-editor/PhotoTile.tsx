"use client";
// One photo in a gallery: the picture, its thumbnail badge, and the buttons to
// make it the thumbnail, move it, or delete it (with a confirm step).

import { useState } from "react";
import type { MenuPhoto } from "@/shared/api/types/menuPhoto";
import { Button } from "@/shared/ui/button/Button";

/** One photo tile. [onMove] receives -1 (earlier) or 1 (later). */
export function PhotoTile({ photo, name, first, last, busy, pending, onMakeThumbnail, onDelete, onMove }: { photo: MenuPhoto; name: string; first: boolean; last: boolean; busy: boolean; pending: boolean; onMakeThumbnail: () => void; onDelete: () => void; onMove: (delta: number) => void }) {
  // True after "Delete" is pressed, until the owner confirms or keeps the photo.
  const [confirming, setConfirming] = useState(false);
  return (
    <figure className="grid gap-1 rounded-md border border-line p-1">
      {/* eslint-disable-next-line @next/next/no-img-element -- photos come from the API's own address, not a Next image */}
      <img src={photo.url} alt={`${name}, photo ${photo.sortOrder + 1}`} className="aspect-[4/3] w-full rounded object-cover" loading="lazy" />
      {photo.thumbnail ? <span className="rounded bg-primary px-2 py-1 text-caption text-on-primary justify-self-start">Thumbnail</span> : null}
      {confirming ? (
        <div className="grid gap-1">
          <p className="text-caption text-ink">Delete this photo?</p>
          <div className="flex gap-1">
            <Button variant="danger" disabled={pending} onClick={onDelete}>Yes, delete</Button>
            <Button variant="secondary" onClick={() => setConfirming(false)}>Keep</Button>
          </div>
        </div>
      ) : (
        <div className="flex flex-wrap gap-1">
          {!photo.thumbnail ? <Button variant="secondary" disabled={pending} onClick={onMakeThumbnail}>Make thumbnail</Button> : null}
          <Button variant="text" disabled={busy || first} onClick={() => onMove(-1)}>Earlier</Button>
          <Button variant="text" disabled={busy || last} onClick={() => onMove(1)}>Later</Button>
          <Button variant="text" disabled={pending} onClick={() => setConfirming(true)}>Delete</Button>
        </div>
      )}
    </figure>
  );
}
