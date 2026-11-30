# イベント来場者管理 (Event Guest Management) — 4D port

A 4D port of the Claris FileMaker sample app
[イベント来場者管理](https://content.claris.com/jpapps/0143) (sample 0143).

Guests register for events, receive an invitation PDF with a QR code, and are
checked in at the reception desk by scanning the code.

## Requirements

- 4D 21.2 LTS (developed and tested with build 21.100691, macOS arm64)
- The QR engine renders in an offscreen web area (`WA Run offscreen
  area`); see docs/PORTING.md for the web-engine findings.

## Running

Open `Project/FMP_EventGuests.4DProject` in 4D. `Start` (On Startup) seeds the
sample data on first run and opens the launcher:

| Screen | Purpose |
|---|---|
| ランチャー | Entry point; buttons for the other screens |
| イベント管理 | Register events, manage each event's guests |
| 来場者編集 | Guest registration (name, e-mail, code, check-in flag) |
| 受付画面 | QR check-in: enter/paste the guest code, check the guest in |
| 設定 | Company name and admin password (default `1`) |

Admin-protected screens (イベント管理, 設定) are gated by `AdminPassword`
(default password: `1`).

## QR invitations

`IssueInvitations` walks one event's guests and, for each guest without an
invitation:

1. renders the guest's UUID as a QR code (`QRGeneratePicture` — a worker
   process driving the same `qrcode.js` library the FileMaker add-on used
   through `WA Run offscreen area`),
2. prints the `Invitation` form to
   `invitations/<eventID>/invitation_<perEventNumber>.pdf`,
3. stores the PDF in the guest record (`invitationPDF`) and sets
   `invitationCreated`.

   Call it as `IssueInvitations($event; True)` to reveal the PDF folder in
   the Finder afterwards — the 招待状発行 button does exactly that.

## Tests

Headless (tool4d):

```sh
tool4d --project Project/FMP_EventGuests.4DProject --data Data/test.4DD \
       --create-data --skip-onstartup --startup-method Test_DataLayer
```

GUI 4D (the QR and PDF paths need the window server):

```sh
4D --project Project/FMP_EventGuests.4DProject --data Data/test.4DD \
   --skip-onstartup --startup-method TestQREngine      # one QR render
4D --project Project/FMP_EventGuests.4DProject --data Data/test.4DD \
   --skip-onstartup --startup-method TestInvitations   # full QR + PDF flow
```

Both write a JSON report to `output/` and log `PASS` on success.

## Layout

```
Project/Sources/Forms/    Launcher, EventManager, GuestEditor, Reception,
                          Settings, AdminPassword, Invitation (print)
Project/Sources/Methods/  Start, SeedDatabase, GetSettings, ValidateAdminPassword,
                          NewGuestCode, CheckInGuest, QRGeneratePicture,
                          QRWorkerMain, QROffscreenEvent,
                          QRWorkerMain, IssueInvitations, Open* screen openers,
                          Test_* test harnesses, dump_on_err (error reporter)
Resources/qr/             qrcode.js + UTF-8 table extracted from the FileMaker
                          file's qrcode add-on, and the page that runs them
build/                    FileMaker dumps (fmp.json / fmp.sqlite) the seed came from
Resources/seed.json       verbatim seed data from the FileMaker app
docs/PORTING.md           field mapping and every porting decision
```
