/**
 * How a guest may pay for a service. The super admin picks one or both per
 * service: `now` (card or mobile money at booking) or `arrival` (pay at the venue).
 */
export const PAY_OPTIONS = ["now", "arrival"] as const;

/** One pay option, such as "now". */
export type PayOption = (typeof PAY_OPTIONS)[number];
