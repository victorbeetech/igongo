"use client";
// The six boxes for the 6-digit code. Typing moves to the next box, Backspace
// on an empty box goes back, the arrow keys move between boxes, and a pasted
// or auto-filled code is spread across all six.

import { useRef, type ClipboardEvent, type KeyboardEvent } from "react";
import { CODE_LENGTH, spreadDigits } from "./codeDigits";

interface CodeBoxesProps {
  /** The six boxes' digits; an empty string for a box with no digit yet. */
  cells: string[];
  /** Sends the new six boxes back to the page. */
  onChange: (cells: string[]) => void;
}

/** Six single-digit boxes that act as one code. */
export function CodeBoxes({ cells, onChange }: CodeBoxesProps) {
  // The box elements, so focus can move between them.
  const boxes = useRef<(HTMLInputElement | null)[]>([]);

  /** Moves focus to box [index], if it exists. */
  function focusBox(index: number) {
    boxes.current[index]?.focus();
  }

  /** A box was typed in (or auto-filled). One digit moves on; several spread. */
  function handleInput(index: number, raw: string) {
    // Step 1: a box with nothing left in it simply clears.
    const typed = raw.replace(/\D/g, "");
    if (typed.length === 0) {
      const cleared = [...cells];
      cleared[index] = "";
      onChange(cleared);
      return;
    }
    // Step 2: one digit fills this box and focus moves to the next one.
    // Several digits (an auto-filled code) spread across the boxes.
    const result = spreadDigits(cells, index, typed);
    onChange(result.cells);
    focusBox(typed.length > 1 ? result.focus : Math.min(index + 1, CODE_LENGTH - 1));
  }

  /** Backspace on an empty box and the arrow keys move between boxes. */
  function handleKey(index: number, event: KeyboardEvent<HTMLInputElement>) {
    if (event.key === "Backspace" && cells[index] === "" && index > 0) {
      event.preventDefault();
      focusBox(index - 1);
    } else if (event.key === "ArrowLeft" && index > 0) {
      event.preventDefault();
      focusBox(index - 1);
    } else if (event.key === "ArrowRight" && index < CODE_LENGTH - 1) {
      event.preventDefault();
      focusBox(index + 1);
    }
  }

  /** A paste into any box fills the code from that box on. */
  function handlePaste(index: number, event: ClipboardEvent<HTMLInputElement>) {
    // Step 1: stop the browser putting the text in the box on its own.
    event.preventDefault();
    // Step 2: spread the pasted digits and move focus to the last one filled.
    const result = spreadDigits(cells, index, event.clipboardData.getData("text"));
    onChange(result.cells);
    focusBox(result.focus);
  }

  return (
    <div role="group" aria-label="6-digit verification code" className="flex w-full justify-between gap-2">
      {cells.map((digit, index) => (
        <input
          key={index}
          ref={(element) => {
            boxes.current[index] = element;
          }}
          id={`code-box-${index}`}
          value={digit}
          onChange={(event) => handleInput(index, event.target.value)}
          onKeyDown={(event) => handleKey(index, event)}
          onPaste={(event) => handlePaste(index, event)}
          // Select the old digit when a box is focused, so the next key replaces it.
          onFocus={(event) => event.target.select()}
          inputMode="numeric"
          pattern="[0-9]*"
          autoComplete={index === 0 ? "one-time-code" : "off"}
          autoFocus={index === 0}
          aria-label={`Digit ${index + 1} of ${CODE_LENGTH}`}
          className="h-14 w-full min-w-0 max-w-14 rounded-md border border-outline bg-surface-alt text-center text-headline font-bold text-ink outline-none focus:border-primary-text focus:ring-2 focus:ring-primary-text/30"
        />
      ))}
    </div>
  );
}
