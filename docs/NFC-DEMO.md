# NFC demo: script for the pitch

[Back to README](../README.md) · [Needs you](NEEDS-YOU.md)

Everything in this script runs on real data from the API. No sample rows. The demo is one phone, one projector, and the same signed-in staff account the whole time.

## What works now

| Mode | What each card tap does | Endpoint |
| --- | --- | --- |
| Meals | Marks the holder as eaten at the meal being served now. A second tap for the same meal says "already eaten". | `POST /api/staff-meals/serve` |
| Attendance | Clocks the holder in or out at "Phone scan", with the time and a "late" flag. A double tap is refused. | `POST /api/attendance/station-clock` |
| Who holds this card | Shows the holder, or for a wristband its event and status. Unassigned cards offer **Assign to a person**. | `POST /api/nfc/tap` |
| Salary | Shows the holder's lifetime net pay and payslip count. Read only. | `GET /api/earnings/staff/:id` |
| Guest check-in | Opens the ticket check screen (read first). A guest's signed ticket QR shows Valid, Used, Forged, Cancelled or Not paid. Check-in is allowed only when the verdict is Valid, and the server enforces it. A typed booking number can't check a guest in. | `POST /api/rooms/tickets/verify`, `POST /api/rooms/tickets/check-in` |
| Enrol cards | Batch enrolling: each blank card gets a person from its **Assign to a person** button, and the scanner stays on. A held card is left alone. | `POST /api/nfc/tap`, `POST /api/cards`, `POST /api/cards/:id/issue` |

Every mode also handles:

- **Card not assigned** (a registered card with no holder): the result card offers **Assign to a person**.
- **Chip not registered**: assign it, which registers the chip as a new card first.
- **Card already held**: "Move to someone else" asks for a second confirmation, returns the card to stock, then gives it to the new person.
- **Wristband in a staff mode**: refused with "Use a staff card".
- **No NFC on the phone**: the banner says so, and **Type the card number instead** still works.
- **Feedback**: each tap plays a click, and a good result gives a light haptic. Results stay in a list of the latest 20 taps.

## Demo script (about 6 minutes)

Prepare before the projector is on:

1. Give the demo phone NFC and open the app, signed in as a supervisor or admin.
2. Make sure at least one staff member has a card with a holder (for example Sam, card `C-00001`), one blank card, and one wristband assigned to an event.
3. Turn on a meal in the super admin (Staff meals), so one meal is being served now.
4. Set the attendance rules so a second tap a few seconds later is refused (the default).

Steps on stage:

1. **Show the home.** Say: "This is the supervisor home. Under *NFC scan* are the modes. One tap of a card does whatever the mode says."
2. **Meals.** Tap *Scan for meals*. The banner says *Mode: Meals · Each tap marks the staff member as eaten.* Tap **Start scanning**. Tap Sam's card: the list shows "Sam ate", with the time. Tap it again: "Sam has already eaten", amber.
3. **Attendance.** Go back, tap *Scan for attendance*, start, tap Sam's card: "Sam clocked in at 08:05". Tap it again straight away: refused as "just tapped". Tap once more after a pause: "clocked out".
4. **Salary.** Go back, *Scan for salary*, tap Sam: the pay line shows lifetime net pay in UGX and the payslip count.
5. **Who holds this card.** Go back, *Who holds this card*, tap a blank card: "Card not assigned", then **Assign to a person**. Search Sam's staff number or name, pick them, confirm. The card now shows Sam.
6. **Already owned.** Tap the same card again in this mode: its holder shows. Tap **Move to someone else**, pick another person: the dialog says it will move, confirm.
7. **Unknown chip and typed fallback.** Tap a chip nobody registered: "Chip not registered", then assign. Then tap **Type the card number instead** and enter `C-00001`: the same result, with no chip needed.
8. **Wristband.** In *Who holds this card*, tap a wristband: its number, status and event. In *Meals*, the same tap says "Use a staff card".

## How to enrol cards (tap by tap)

Do the staff member first, then the card, then scan.

**On the phone (admin or supervisor):**

1. Open the app and go to the home. Under **NFC scan**, tap **Enrol cards**.
2. Tap **Start scanning**.
3. Hold a blank card to the phone. The result says **Chip not registered** or **Card not assigned**.
4. Tap **Assign to a person** on that result card.
5. Type the staff name or number and tap **Search staff**. Tap the right person, then **Give card**.
6. The scanner is still on. Tap the next blank card and repeat from step 4. A card already held says **Already held by** and is left alone.
7. Tap **Stop scanning** when done. To move a held card, use **Who holds this card**.

**On the web (admin):**

1. Open **Staff cards**. Type the card's chip UID (from the phone's result) in **Enrol a card**, then tap **Enrol card to stock**.
2. Open the new card from the list. Under **Issue this card to**, choose the person and tap **Issue card**.
3. The printable Staff ID card for that person is on the same page. Print it with **Print card**.

**The full set-up order:** create the staff member, print their Staff ID card, enrol the card (phone or web), then scan for meals and attendance.

## What needs the owner's hands

- **iPhone NFC:** the app asks for the NFC Tag Reading capability (`Runner.entitlements`, `Info.plist`). Turn it on in developer.apple.com for `ug.co.igongo.igongo`, then rebuild in Xcode (see [MAC-STEPS.md](MAC-STEPS.md)). Without it, iPhone reads fail and the typed card number is the fallback.
- **A real phone test:** nothing in the cloud can read NFC. Run the demo once on the real phone before the day, with one card and one wristband.
- **Tags and cards:** the hotel cards are NTAG213 (see [NEEDS-YOU.md](NEEDS-YOU.md)). A new blank card gets its chip UID when it is first tapped in *Who holds this card*. Buy blank NTAG213 cards, or use the cards already in the hotel.
- **Projector:** show the phone with a screen mirror, or read the result cards aloud.

## Not built yet (say so on stage, if asked)

- **Guest check-in by chip.** Guest check-in uses the signed ticket QR, not a chip. Linking a guest's card or wristband to their booking is the next step, after the other modes.

- **Leave, shift check, access, guest check-in, room and orders modes.** The endpoints for them are not mapped in the NFC tap yet. Each would be one value in `scan_mode.dart` and one case in `scan_actions.dart`.
- **Mark salary paid.** The Salary mode only shows pay. Marking it paid is a separate step that needs its own confirmation.
- **Writing a chip.** The phone reads a chip's UID and registers it on the card. It does not write data onto the chip.
- **Room keys and table tags.** No module stores a UID for these yet.

## Where it lives

- API: `apps/api/src/wiring/staff/nfc-tap-router.ts` (route `POST /api/nfc/tap`), tested in `apps/api/test/staff-day.test.ts`.
- App: `apps/igongo/lib/shared/nfc/` (the reader, the tap model, the API calls, the scan modes and their screen, the assign sheet), with the home section in `role_home_screen.dart`.
