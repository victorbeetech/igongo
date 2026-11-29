// VAT for the food ordering module. Menu prices already include the tax, so
// nothing is added on top: the tax is worked out from the total for display.
// The rate lives here only, so a change is made in one place.

/** The VAT rate on menu prices (18%). */
export const VAT_RATE = 0.18;

/** The part of [total] that is VAT, already inside it: total - total / (1 + rate), in whole shillings. */
export function vatIncluded(total: number): number {
  // Step 1: remove the tax from the gross amount, rounding to whole shillings.
  return Math.round(total - total / (1 + VAT_RATE));
}
