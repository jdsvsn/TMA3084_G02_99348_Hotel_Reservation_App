# REQ-12: Booking summary with long-stay discount

**User story:** As a guest, after choosing a room I want to see a summary of my booking with the price breakdown, so that I know exactly what I will pay. If I stay 7 nights or more, I get a 10% discount.

## Rules
- **R1:** Subtotal = price per night x number of nights.
- **R2:** Stays of 7 nights or more get a 10% discount on the subtotal. Stays of 1-6 nights get no discount.
- **R3:** Total = subtotal - discount.
- **R4:** Amounts are in RM with 2 decimals. The discount is rounded to the nearest sen, with halves rounded up (calculated in whole sen).

## Acceptance criteria
| AC | Given | When | Then |
|---|---|---|---|
| AC1 | The guest is on the room list | They tap a room | A Booking Summary screen opens showing the guest name, room name and type, guests and nights. The "Selected ..." SnackBar still appears. |
| AC2 | The Booking Summary is open | It is shown | It shows the price per night and the subtotal (e.g. Rajang Deluxe, 3 nights: RM 540.00). |
| AC3 | The stay is 7 or more nights | The summary or room list is shown | The summary shows "Long-stay discount (10%)" as a negative amount and total = subtotal - 10% (Rajang Deluxe, 7 nights: RM 1260.00 - RM 126.00 = RM 1134.00). Exactly 7 nights qualifies. *(Added in v2)* The room list total chip and the "Selected ..." SnackBar show the same discounted total, and each card shows a "10% off" chip. |
| AC4 | The stay is 1-6 nights | The summary or room list is shown | No discount line or "10% off" chip is shown, total = subtotal, and the summary shows the hint "Stay 7 nights or more to get 10% off" (6 nights: RM 1080.00). |
| AC5 | The Booking Summary is open | The guest taps Confirm Booking | A SnackBar shows "Booking confirmed for <name> - total <total>" (the discounted total), and the app returns to the booking form. |

## Change history
- **v1 (AI draft):** AC1-AC5 covered the summary screen only.
- **v2:** A review found that the room list and SnackBar still showed the undiscounted total for 7+ nights, contradicting AC3. AC3 and AC4 were extended to cover the room list, and all prices now come from `Booking.totalFor`.
