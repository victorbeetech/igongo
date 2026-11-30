"use client";

import Image from "next/image";
// The holder's photo in a circle, or their initials when no photo is uploaded.

/** The initials of [name], such as "KD" for "Kamukama Denis". */
function initialsOf(name: string): string {
  return name.split(/\s+/).filter(Boolean).slice(0, 2).map((w) => w.charAt(0).toUpperCase()).join("");
}

/** A round photo (or initials) of [size] pixels. */
export function PortalAvatar({ name, photoUrl, size = 72 }: { name: string; photoUrl: string | null; size?: number }) {
  if (photoUrl) {
    // The photo is a plain image; alt text names the person for screen readers.
    return <Image src={photoUrl} alt={name} width={size} height={size} unoptimized className="shrink-0 rounded-full object-cover" style={{ width: size, height: size }} />;
  }
  return (
    <span aria-label={name} className="flex shrink-0 items-center justify-center rounded-full bg-primary text-on-primary font-bold" style={{ width: size, height: size }}>
      {initialsOf(name)}
    </span>
  );
}
