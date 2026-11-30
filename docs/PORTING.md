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

`QRGeneratePicture` → `QRWorkerMain` render one code per call in a worker
process that runs `WA Run offscreen area` against `Resources/qr/qr.html`
(the `qrcode.js` library the FileMaker add-on used). The area's `onEvent`
callback (`QROffscreenEvent`) evaluates `makeQR()` on `On End URL Loading`
and the command returns the GIF data URL directly — no window, no form, no
polling. Every pitfall below was hit and verified:

1. **The offscreen area uses the embedded engine (CEF) — and it works.**
   The embedded engine never loads a page in an on-screen web area of this
   install (that is why the first port drove a form with
   `webEngine: "system"`), but `WA Run offscreen area` renders fine with
   it, in the main process as well as inside a worker.
2. **CEF loads `file://` subresources.** Unlike WKWebView, the raw
   `qr.html` template referencing `<script src="qrcode.js">` works as-is —
   no library inlining needed.
3. **Configure the area with a plain object + `Formula(project method)`.**
   The documented class-instance form (`Function onEvent`) also works in
   the main process; the plain-object form is the one verified inside
   worker processes, so that is what ships.
4. **JavaScript argument separators are COMMAS.** `makeQR("…"; 'M'; 8; 16)`
   is a silent JS syntax error — `WA Evaluate JavaScript` returns `""`
   without any error anywhere. This bit twice.
5. **The GIF comes back as a full data URL** — strip the `data:…;base64,`
   prefix before `BASE64 DECODE` (the old form did the stripping; after the
   refactor the caller does).
6. **Objects passed through `CALL WORKER` are copied** unless shared — a
   `Signal` wrapped in a plain object arrives as a copy and its
   `trigger()`/`release()` never wakes the caller. Pass the signal
   **directly** as the parameter and return the result through it
   (`Use($signal) … End use` + `trigger()`).
7. **`Blob` has no `.size` member** in 21.2 — reading it raises -10716
   "Object or Collection Expected". Use the `Blob size` command.
8. **dotSize 8 / margin 16 render at 2×** (264 px for a version-3 UUID QR)
   so the code stays crisp when the form scales it into a 132 pt box.

Form-era notes (the `QREngine` form this replaced): the on-screen web area
needed `webEngine: "system"`, WKWebView refused `file://` subresources for
`WA SET PAGE CONTENT` (libraries had to be inlined), WA commands only
worked from inside the form method, and the non-blocking
`DIALOG(form; data; *)` closed itself with `ACCEPT` while the worker
polled a form-data flag.

## Printing the invitation

`IssueInvitations` prints the `Invitation` form per guest with
`SET PRINT OPTION(Destination option; 3; $path)` + `OPEN PRINTING JOB` /
`PRINT FORM` / `CLOSE PRINTING JOB`, then waits for the PDF file to exist,
exceed 1000 bytes and stabilise before reading it into `invitationPDF`.

1. **PRINT FORM shifts the whole form by the page-setup margins and clips
   to the printable area.** With the default macOS margins (0.25 in = 18 pt)
   a form sized to the full A4 page (595 pt) only prints inside
   x ∈ [18, 577] — the PDF page is still 595 pt wide, but a clip rectangle
   `18 … 577 … W n` in the content stream cuts everything beyond. The
   original layout's QR box (x 480–600) was largely unprintable, which is
   why the QR came out truncated on the right. Keep right-edge objects
   inside x ≤ 577 (and the body above the `markerBody` line).
2. **Picture inputs default to `truncatedCenter`** — an image larger than
   the object is cropped, not scaled. `picQR` now sets
   `"pictureFormat": "scaled"` and a 132 pt box that matches the 2× QR
   GIF. (A stray `scale: "proportionalCenter"` key on the object was
   removed as well.)
3. `IssueInvitations($event; $reveal)` takes a second parameter: when
   `$reveal` is `True` it calls `SHOW ON DISK` on the event's PDF folder
   after issuing (the EventManager button passes `True`, tests pass
   `False`).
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
