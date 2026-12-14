/** Included bookings a member may hold in one calendar month. */
export const MONTHLY_BOOKING_LIMIT = 10;

/**
 * When false, a member cannot book past the monthly limit, including extra requests.
 * Set true to allow an extra booking after that limit.
 */
export const isExtraBooking = true;

/** Charged for each booking after the monthly limit. */
export const EXTRA_BOOKING_PRICE = 500;
