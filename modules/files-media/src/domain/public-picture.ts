/**
 * Which uploaded files guests may see without signing in. Only the pictures of
 * the guest home banners, so a file for staff or a fault report is never public.
 */

/** The purposes whose pictures are public: the home banners and the logo. */
export const PUBLIC_PICTURE_PURPOSES: readonly string[] = ["banner", "logo"];

/** True when [file] is a picture for a public purpose, which guests and visitors may open. */
export function isPublicPicture(file: { purpose: string; type: string }): boolean {
  // Step 1: the purpose must be one of the public ones.
  if (!PUBLIC_PICTURE_PURPOSES.includes(file.purpose)) return false;
  // Step 2: and the file must really be a picture, not any other type.
  return file.type.startsWith("image/");
}
