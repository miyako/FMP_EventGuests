# Porting notes: FileMaker 0143 イベント来場者管理 → 4D

Everything below was measured on macOS arm64, 4D 21.2 LTS build 21.100691,
with the project at `compatibilityVersion: 2102` and `tokenizedText: false`.

## Field mapping

| FileMaker (T0100_イベント / T0110_来場者 / M0000_システム) | 4D table.field | Note |
|---|---|---|
| `Ft_イベント名` | `Events.name` | |
| `Fn_T0100イベントID` | `Events.ID` | folded into the autosequence primary key |
| `Ft_会場` | `Events.venue` | |
| `Fd_開催日` | `Events.eventDate` | date |
| `Fi_開催時刻` | `Events.eventTime` | **Text**, see below |
| `Cn_来場予定者数` | — | calculated in FM; derived via relation in 4D |
| `Ft_氏名` | `Guests.name` | |
| `Fn_T0110来場者ID` | `Guests.guestID` | |
| `Fn_来場Fg` | `Guests.attended` | boolean |
| `Fn_T0100イベントID` | `Guests.eventID` | many-to-one relation |
| `Fn_PDF作成Fg` | `Guests.invitationCreated` | boolean |
| `Ft_書き出しコード` | `Guests.guestCode` | QR payload |
| `Ft_メールアドレス` | `Guests.email` | |
| `Ft_UUID` | — | folded into `guestCode` (see below) |
| `Fo_書き出しバーコード` | `Guests.qrImage` | picture, rendered by 4D |
| `Fo_案内PDF` | `Guests.invitationPDF` | BLOB |
| `Fn_イベントごと来場者番号` | `Guests.perEventNumber` | PDF file name component |
| `Fn_メール送信Fg` | `Guests.mailSent` | boolean (mail sending not ported) |
| `Ft_会社名` | `Settings.companyName` | single-record settings table |
| `Ft_管理者パスワード` | `Settings.adminPassword` | default `1` |
| `Go_Qrコード` / `Go_考学舎ロゴ` | — | FM container pictures; not ported |

## Decisions

- **`eventTime` is a Text field.** The FileMaker time field was seeded with
  `"10:00:00"` strings. A 4D time field (catalog type 9) comes back through
  ORDA as a NUMBER of seconds (`Value type`=1, `String()` → `"36000"`), which
  then renders in a time-formatted input as "10 hours 0m". Storing the string
  verbatim and hinting the input as text keeps the original display.
- **`guestCode` is the UUID.** The FM file carried both `Ft_UUID` and a
  barcode export field; the port generates one UUID per guest
  (`NewGuestCode`) and uses it both as the QR payload and the reception
  check-in key.
- **UTF-8 QR instead of Shift-JIS.** The FM add-on shipped a `qrcode_UTF8.js`
  table; the port inlines both libraries unchanged.
- **Containers → picture/BLOB.** FM container fields became a picture field
  (`qrImage`) and a BLOB (`invitationPDF`); the PDF also lives on disk under
  `invitations/<eventID>/`.

## QR rendering pipeline (the hard part)

`QREngine` is a one-object form: a web area plus the `qrcode.js` library the
FileMaker add-on used. `QRGeneratePicture` → `QRWorkerMain` → the form method
render one code per call. Every pitfall below was hit and verified:

1. **The web area must be the system engine.** `webEngine: "embedded"` (CEF)
   in this install never loads a page — helpers spawn but nothing loads, and
   `WA Evaluate JavaScript` **blocks forever** returning `""`. Use
   `"webEngine": "system"` (WKWebView).
2. **WKWebView refuses `file://` subresources** for pages pushed with
   `WA SET PAGE CONTENT`: `<script src="qrcode.js">` never loads while
   `typeof makeQR` already answers. Inline the libraries into the HTML.
3. **WA commands only work inside the form context.** From the process that
   opened the dialog, `OBJECT Get pointer(Object named; …)` returns Null and
   WA calls no-op silently. All web-area code lives in the form method.
4. **Objects passed through `CALL WORKER` are copied** unless shared — a
   `Signal` wrapped in a plain object arrives as a copy and its
   `trigger()`/`release()` never wakes the caller. Pass the signal **directly**
   as the parameter and return the result through it
   (`Use($signal) … End use` + `trigger()`).
5. **`DIALOG(form; data; *)` is non-blocking; the form closes itself with
   `ACCEPT`.** 4D manages the window cleanup — do not `CLOSE WINDOW`. The
   worker polls the form-data flag (`qrDone`) with `DELAY PROCESS` yields,
   which is also what lets the form events run.
6. **`Blob` has no `.size` member** in 21.2 — reading it raises -10716
   "Object or Collection Expected". Use the `Blob size` command.
7. **JS strings for `WA Evaluate JavaScript` use commas**, not 4D semicolons:
   `makeQR('x', 'M', 4, 8)`.
8. **`File.path` returns path tokens unresolved** (`/PACKAGE/…`); build real
   URLs with `"file://"+Convert path system to POSIX(File(…).platformPath)`.
9. Signals are created with the `New signal` command — `4D.Signal.new()`
   raises -10749.

## Printing the invitation PDF

- `SET PRINT OPTION(Destination option; 3; $path)` **before**
  `OPEN PRINTING JOB`; the path must be **POSIX** (`Convert path system to
  POSIX(platformPath)` — `platformPath` alone is HFS and
  `File($path; fk posix path)` then fails with "A valid posix path was
  expected").
- **The form needs print markers.** A printer form without `markerHeader` /
  `markerBody` has a zero-height detail area: the PDF file is created, writes
  a 32-byte header, then stalls forever — no error anywhere. Declaring the
  markers fixed it instantly (32 B → 30 KB per invitation).
- The PDF is written **asynchronously** after `CLOSE PRINTING JOB` (20 R4+).
  Poll until the file exists **and its size has stabilized** above a content
  threshold; quitting early truncates every file at the header.
- Verify printed output by rendering it (OCR / image), never by file size —
  a valid-size PDF can still be blank.

## List boxes

- A list box bound to a collection or entity selection (`Form.guests` with
  `This.xxx` columns) must declare **`"listboxType": "collection"`** in the
  form JSON. Absent, it defaults to the array type: headers render, rows do
  not, and nothing errors. (`dataSourceTypeHint` is a different property --
  columns/inputs/tabs only.) Verified by capture: 11 guest rows appear once
  the property is set.

## Other findings

- `Append text to document` takes a document reference, not a path (error 13);
  `WRITE PICTURE FILE` is the command (not `WRITE PICTURE TO FILE`).
- `FORM SCREENSHOT($shot)` (current form, in form context) is the working
  signature; the window-argument form raises error 8.
- Headless test entry points must live in `Project/Sources/Methods/` —
  `--startup-method` resolves project methods only, and a nonexistent name
  fails silently.
- `--data … --create-data` instead of `--dataless` when the test needs the
  datastore.
- Keep scratch artifacts out of `/tmp` (clobbered by other sessions) — use
  the project folder.
