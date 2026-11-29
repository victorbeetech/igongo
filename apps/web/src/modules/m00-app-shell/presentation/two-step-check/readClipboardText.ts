// Reads the text on the clipboard for the "Paste code" button. Browsers only
// allow this when the person has pressed a button, and may refuse it, so a
// refusal is reported as null and the page asks for typing instead.

/** The clipboard's text, or null when the browser does not allow reading it. */
export async function readClipboardText(): Promise<string | null> {
  try {
    // Step 1: ask the browser for the clipboard text (it may prompt the person).
    return await navigator.clipboard.readText();
  } catch {
    // Step 2: the clipboard is blocked, missing or empty of permission: say so.
    return null;
  }
}
