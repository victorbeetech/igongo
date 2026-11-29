"use client";
// The photo gallery of one dish or outlet: add photos, then each photo can be
// made the thumbnail, moved earlier or later, or deleted (after a confirm step).

import { useQueryClient } from "@tanstack/react-query";
import { usePhotoActions } from "@/modules/m61-menu-catalogue/data/menuApi";
import { PHOTO_ACCEPT, photoProblem } from "@/modules/m61-menu-catalogue/domain/photoFile";
import type { MenuPhoto } from "@/shared/api/types/menuPhoto";
import { showToast } from "@/shared/ui/toast/toast";
import { PhotoTile } from "./PhotoTile";

/** The gallery at [photosPath] (its photos address), named [name], showing [photos]. */
export function PhotoGallery({ photosPath, name, photos: unsorted }: { photosPath: string; name: string; photos: MenuPhoto[] }) {
  const actions = usePhotoActions(photosPath);
  const client = useQueryClient();
  // The photos in gallery order.
  const photos = [...unsorted].sort((a, b) => a.sortOrder - b.sortOrder);
  const busy = actions.add.isPending || actions.reorder.isPending;
  // Pick a unique input ID per gallery path, so two galleries on one page never clash.
  const inputId = `photos-${photosPath.replace(/[^a-z0-9]/gi, "-")}`;

  /** Checks the chosen files, then uploads them one after another. */
  const pick = (files: FileList | null) => {
    const list = [...(files ?? [])];
    // Step 1: any bad file stops the whole pick, with its reason.
    const problem = list.map(photoProblem).find(Boolean);
    if (problem) return showToast(problem);
    if (list.length === 0) return;
    // Step 2: upload; the cache refreshes even if one photo fails part way.
    actions.add.mutate(list, { onSettled: () => client.invalidateQueries({ queryKey: ["menu"] }) });
  };

  /** Swaps this photo with its neighbour and saves the new order. */
  const move = (index: number, delta: number) => {
    const ids = photos.map((p) => p.id);
    const target = index + delta;
    if (target < 0 || target >= ids.length) return;
    [ids[index], ids[target]] = [ids[target] ?? "", ids[index] ?? ""];
    actions.reorder.mutate(ids);
  };

  return (
    <div className="grid gap-2">
      {/* The file picker, styled as a button. */}
      <div className="flex flex-wrap items-center gap-2">
        <label htmlFor={inputId} className={`cursor-pointer rounded-md border border-line px-3 py-2 text-body text-ink hover:bg-surface-alt ${busy ? "pointer-events-none opacity-60" : ""}`}>
          {actions.add.isPending ? "Adding photos…" : "Add photos"}
        </label>
        <input id={inputId} type="file" multiple accept={PHOTO_ACCEPT} disabled={busy} className="sr-only" onChange={(e) => { pick(e.target.files); e.target.value = ""; }} />
        <span className="text-caption text-muted">JPEG, PNG or WebP, up to 5 MB each.</span>
      </div>
      {photos.length === 0 ? (
        <p className="text-body text-muted">No photos yet. Add a few photos, such as the plate, the kitchen or the room.</p>
      ) : (
        <ul className="grid grid-cols-2 gap-3 sm:grid-cols-3">
          {photos.map((p, i) => (
            <li key={p.id}>
              <PhotoTile
                photo={p}
                name={name}
                first={i === 0}
                last={i === photos.length - 1}
                busy={busy}
                onMakeThumbnail={() => actions.thumbnail.mutate(p.id)}
                onDelete={() => actions.remove.mutate(p.id)}
                pending={actions.thumbnail.isPending || actions.remove.isPending}
                onMove={(delta) => move(i, delta)}
              />
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}
