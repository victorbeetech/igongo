"use client";
// S00-16 Two-factor check: the second step of signing in, for accounts with
// 2-step on. The 6-digit code from the authenticator app, or one of the
// recovery codes if the phone is lost (each recovery code works once).
//
// The look follows the approved design. The sign-in behaviour is unchanged:
// the same two API calls, the same checks, and the same messages from the
// server (including the lockout message). The design's mock timer and its
// fake links were not carried over: the authenticator app makes its own codes,
// so there is nothing to resend.

import { useQueryClient } from "@tanstack/react-query";
import { ArrowLeft, ClipboardPaste, KeyRound } from "lucide-react";
import { useState, type FormEvent } from "react";
import { verifyRecoveryCode, verifyTwoStepCode } from "@/modules/m04-users-login/data/securityApi";
import { ApiError } from "@/shared/api/ApiError";
import { useAddress } from "@/shared/navigation/useAddress";
import { Button } from "@/shared/ui/button/Button";
import { TextInput } from "@/shared/ui/field/TextInput";
import { CodeBoxes } from "./CodeBoxes";
import { CODE_LENGTH, emptyCells, spreadDigits } from "./codeDigits";
import { readClipboardText } from "./readClipboardText";
import { TwoStepFrame } from "./TwoStepFrame";

/** The 2-step code page. */
export function TwoStepCheckPage() {
  const address = useAddress();
  const client = useQueryClient();
  // Step 1 state: recovery mode shows one box for a recovery code; otherwise the six boxes.
  const [recovery, setRecovery] = useState(false);
  const [cells, setCells] = useState<string[]>(emptyCells);
  const [recoveryCode, setRecoveryCode] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  // Step 2: what the person has entered, in whichever mode is showing.
  const code = recovery ? recoveryCode.trim() : cells.join("");
  // Step 3: the button waits until a full code is in (six digits, or the recovery code's length).
  const incomplete = code.length < CODE_LENGTH;

  /** Checks the code, then opens the portal. */
  async function submit(event: FormEvent) {
    event.preventDefault();
    setBusy(true);
    setError(null);
    try {
      // Step 1: check the recovery code, or the authenticator code (digits only).
      await (recovery ? verifyRecoveryCode(code) : verifyTwoStepCode(code));
      // Step 2: refresh what the app knows about the person, then open the portal.
      await client.invalidateQueries();
      address.push("/home");
    } catch (e) {
      // Step 3: show the server's message (such as a lockout), or a plain one.
      setError(e instanceof ApiError ? e.message : "That code did not work. Try again.");
    } finally {
      setBusy(false);
    }
  }

  /** Puts the copied code into the six boxes. */
  async function pasteCode() {
    // Step 1: read the clipboard; the browser may refuse it.
    const text = await readClipboardText();
    if (text === null) {
      setError("Your browser did not allow paste. Type the code into the boxes.");
      return;
    }
    // Step 2: spread the copied digits across the boxes.
    setError(null);
    setCells(spreadDigits(cells, 0, text).cells);
  }

  /** Switches between the authenticator code and a recovery code, clearing both. */
  function toggleRecovery() {
    setRecovery(!recovery);
    setCells(emptyCells());
    setRecoveryCode("");
    setError(null);
  }

  return (
    <TwoStepFrame>
      {/* Step 1: the eyebrow, the title and the instruction. */}
      <div className="flex items-center gap-2">
        <span className="h-px w-6 bg-outline" aria-hidden="true" />
        <span className="text-caption font-bold uppercase tracking-widest text-primary-text">Igongo Royal Hospitality</span>
        <span className="h-px w-6 bg-outline" aria-hidden="true" />
      </div>
      <h1 className="font-brand text-display font-bold text-ink">Two-factor check</h1>
      <p className="max-w-sm text-body text-muted">
        {recovery
          ? "Type one of the recovery codes you saved when you turned on 2-step. Each one works once."
          : "Open your authenticator app and enter the 6-digit confirmation code generated for your Igongo account."}
      </p>

      <form onSubmit={submit} className="grid w-full gap-4 text-left">
        {/* Step 2: the code boxes, or the single recovery code box. */}
        {recovery ? (
          <TextInput
            label="Recovery code"
            value={recoveryCode}
            onChange={setRecoveryCode}
            autoComplete="one-time-code"
            hint="abcde-12345"
            required
          />
        ) : (
          <div className="grid gap-2">
            <p className="text-label font-bold text-ink">6-digit verification code</p>
            <CodeBoxes cells={cells} onChange={setCells} />
          </div>
        )}

        {/* Step 3: the error, if the last try failed (including a lockout). */}
        {error && (
          <p role="alert" className="rounded-md border border-error/40 bg-error/10 p-3 text-caption text-error">
            {error}
          </p>
        )}

        {/* Step 4: the main button. */}
        <Button type="submit" block disabled={busy || incomplete}>
          {busy ? "Checking…" : "Verify & Continue"}
        </Button>

        {/* Step 5: paste the code (authenticator mode only). */}
        {!recovery && (
          <div className="flex justify-start">
            <Button variant="text" onClick={pasteCode} icon={<ClipboardPaste size={16} aria-hidden="true" />}>
              Paste code
            </Button>
          </div>
        )}
      </form>

      {/* Step 6: the fallback links. The backup-code link switches the form to a recovery code. */}
      <div className="flex flex-col items-center gap-1">
        <Button variant="text" onClick={toggleRecovery} icon={<KeyRound size={16} aria-hidden="true" />}>
          {recovery ? "Use the authenticator app instead" : "Lost your authenticator? Use backup code"}
        </Button>
        <Button variant="text" href="/sign-in" icon={<ArrowLeft size={16} aria-hidden="true" />}>
          Back to sign in
        </Button>
      </div>
    </TwoStepFrame>
  );
}
