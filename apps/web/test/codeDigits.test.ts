// Unit tests for the two-step code boxes: digits only, and a pasted code spread
// across the boxes from the box that was pasted into. Run with `pnpm test:unit`.

import { test } from "node:test";
import assert from "node:assert/strict";
import { emptyCells, onlyDigits, spreadDigits } from "../src/modules/m00-app-shell/presentation/two-step-check/codeDigits.ts";

test("there are six empty boxes", () => {
  assert.deepEqual(emptyCells(), ["", "", "", "", "", ""]);
});

test("only digits are kept from a pasted code", () => {
  assert.equal(onlyDigits("12 34-56\n"), "123456");
});

test("a whole code pasted into the first box fills all six", () => {
  const result = spreadDigits(emptyCells(), 0, "123456");
  assert.deepEqual(result.cells, ["1", "2", "3", "4", "5", "6"]);
  assert.equal(result.focus, 5);
});

test("a paste from box 2 keeps the boxes before it and drops extra digits", () => {
  const result = spreadDigits(["1", "2", "", "", "", ""], 2, "9876543");
  assert.deepEqual(result.cells, ["1", "2", "9", "8", "7", "6"]);
  assert.equal(result.focus, 5);
});
