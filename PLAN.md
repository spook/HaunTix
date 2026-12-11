# HaunTix v2 Plan

Living document. Started Dec 10th, 2026.

## 1. Targets

- **Throughput:** at least 4–5 complete transactions per minute per station;
  faster is better. The UI and database must never be what the line waits on.
  Each sale's time budget belongs to the customer, the card tap and the printer.
- **Ease of use:** a seasonal attendant is productive after a 5-minute
  walkthrough. One main screen; pop-ups only for payment and exceptions.
- **Offline-first:** a station keeps selling with no network: no LAN, no
  internet, no Square, no Ticket Tailor. Cash sales always work, and card sales
  need only the Terminal's own link to Square.
- **General purpose:** no haunt- or farm-specific logic in code. Venue,
  events, sessions, products, prices, discounts and printed text are all
  configuration or database rows.
- **First deployment:** Fall Mountain Farm, fall season 2027, 2–3 booth
  stations plus an off-site replica at home.

## 2. Key decisions

| Decision | Choice | Why |
|---|---|---|
| Repository | Keep `spook/HaunTix`; v1 frozen at tag `v1.0`; delete `HaunTix2` | Keeps the URL and history. A rename later is allowed (GitHub redirects). |
| Language | Perl 5 | Reuses the v1 domain modules. Speed is bound by I/O and people, not the CPU. It's also the house language for farm tooling. |
| GUI | GTK3 via `libgtk3-perl`, fullscreen, CSS-themed | Mature and packaged on Debian, Ubuntu and Raspberry Pi OS. Touch-capable. Keep the UI layer thin so a later GTK4 move is cheap. |
| Online sales | Ticket Tailor (TT) | Already in use at the farm. The v1 web component is dropped. |
| Card payments | Square Terminal + Terminal API | The only Square card hardware usable from Linux. It does tap, chip and swipe, and can be tested in the sandbox without hardware. |
| Database | MariaDB per station, async multi-source replication | Galera blocks writes on a node cut off from the cluster, which is unacceptable at a till. |
| License | MIT | |
| Platforms | Fresh installs only. POS stations: Ubuntu 24.04 or 26.04 Desktop (x86), or Raspberry Pi OS (Debian, ARM64). Off-site copy: Ubuntu Server. | No v1 data carried over; v2 starts with empty databases. Perl 5.36+ and MariaDB 10.11+ from the distro packages. |

## 3. Architecture

```
 ┌──────────── Booth LAN (farm CPE / Ubiquiti P2P) ────────────┐
 │                                                             │
 │  Station A               Station B               Station C  │
 │  ┌───────────────┐      ┌───────────────┐                   │
 │  │ hauntix-pos   │      │ hauntix-pos   │       ...         │
 │  │ (GTK3)        │      │               │                   │
 │  │ MariaDB  ◄────┼─────►│ MariaDB  ◄────┼──►                │
 │  └──┬──┬──┬──┬───┘      └───────────────┘                   │
 │     │  │  │  └ USB 2D scanner                               │
 │     │  │  └─── receipt printer ── cash drawer               │
 │     │  └────── ticket / wristband printer                   │
 │     └───────── Square Terminal (Wi-Fi/Ethernet, own link)   │
 └─────┬───────────────────────────────────────────────────────┘
       │ HTTPS (direct or via proxy): Ticket Tailor API, Square API
       │ WireGuard: replication to home
       ▼
  Off-site replica (home)  ── reports, backups, accounting export
```

### 3.1 Data model (v2 sketch)

Extends the v1 schema (`share/sql/hauntix_create.sql`) with:

- **venue**: name, address, receipt and ticket text, policies. Replaces the
  `[haunt]` config section.
- **event / session**: what is sold for which day or time slot, with
  capacity. Generalises v1 `shows`. Linked to online-service events through
  `online_link`.
- **product**: admission tiers, add-ons (Ani-Feed, hayride, s'mores),
  retail, with price and tax class. Linked to online ticket types through
  `online_link`.
- **online_ticket**: local copy of tickets from every online service, keyed
  by (source, ext_id), for offline scan validation.
- **station / drawer / shift**: per-station cash drawer with open and close
  counts, over/short.
- **outbox**: queued external calls (online check-ins, etc.) for when the
  network returns.

Keys: globally unique, station-prefixed (as v1's `trnId` was), or UUIDs.
No reliance on `auto_increment_offset`. Rows are owned by the station that
wrote them. Tables are insert-mostly; state changes go in as new rows, not
updates, wherever practical, so replication cannot conflict.

### 3.2 Replication

- Every station runs MariaDB and writes only to its own server.
- Each station replicates every other station's writes (multi-source async
  replication, one channel per peer). GTIDs use a distinct `server_id` and
  `gtid_domain_id` per station.
- Home runs a read-only replica of all stations over WireGuard (outbound UDP
  from the farm). If WireGuard is blocked, the fallback is a periodic
  `mariadb-dump` shipped over HTTPS through the proxy.
- Cross-station capacity is eventually consistent. TT holds the
  authoritative online limits; booth limits are soft with an on-screen
  warning (v1's `pos.warn_amount` pattern).

### 3.3 Online ticketing plug-ins (Ticket Tailor first)

Each online service is a plug-in, `htx::online::NAME`, listed in
`[online] sources`. A plug-in implements `sync` (fetch tickets into
`online_ticket` via `put_ticket`) and `checkin_call` (the request that marks
a ticket used). Scanning (`htx::admit`) and delivery (`htx::outbox`,
`bin/htx-online-sync`) are the same for every service. Ticket Tailor
(`htx::online::tt`) is the first plug-in.


- **Sync in (poll):** events, occurrences, ticket types, orders and issued
  tickets, kept in local tables. The API allows 5,000 requests per 30 minutes,
  which is ample. Incremental sync uses `updated_at` / pagination cursors.
- **Scan at POS:** the scanner acts as a keyboard. The barcode is looked up
  locally, the screen shows the holder, ticket type, date and the
  valid/used/wrong-day verdict, and the TT check-in is POSTed through the
  outbox. It works offline against the local mirror.
- **Capacity sharing:** booth sales per day feed the online-limit logic
  already used by the farm's site-status tooling, so web and booth don't
  oversell together.
- **Reporting:** TT and booth counts land in one database, which can feed the
  farm's daily tix-counts reconciliation directly.
- **To verify:** whether the TT API can create orders and issued tickets.
  If yes, booth sales can optionally be mirrored into TT. If no, TT stays
  web-only and HaunTix shares only counts.

### 3.4 Card-payment plug-ins (Square first)

Each card processor is a plug-in, `htx::card::NAME`, chosen by `[card] via`.
A plug-in implements `start` (send the amount to the reader, returning at
once), `poll` (pending, approved, declined, canceled or error) and `cancel`.
The POS screen polls every half second, so it never freezes while the
customer pays, and the Card button turns into Cancel. Each payment records
the plug-in in `payment.card_via`. `htx::card::demo` is a pretend reader for
training; `htx::card::square` is the Square Terminal.


- The Square Terminal pairs with the station via the Devices API, and each
  station has its own Terminal.
- Flow: POS creates a Terminal checkout for the amount → the customer taps,
  inserts or swipes on the Terminal → the POS polls the checkout status (no
  inbound webhook needed at the farm) → completed, cancelled or timed out.
- Item detail goes into the Square order so Square-side reporting and
  reconciliation stay itemised.
- Develop against the Square sandbox; no hardware needed until integration.

### 3.5 Network and proxy

- All outbound HTTP goes through one module (`htx::http`) that
  honours `HTTPS_PROXY` / `NO_PROXY` and a config override, with timeouts and
  retry policy in one place.
- Station-to-station traffic (MariaDB replication, :3306) stays on the LAN
  and never goes through the proxy.

### 3.6 Printing and peripherals

- Receipt printer: ESC/POS thermal. First candidate is the v1 Epson M129C
  (TM-T88 family). HaunTix formats the receipt itself (`htx::receipt`) and
  sends raw bytes through a **raw CUPS queue** (`lpr:receipt-1`), as v1 did.
  Driver-based queues were slow in v1, so none are used. Direct device and
  TCP 9100 targets also work. Watch: CUPS marks raw queues deprecated; if a
  future release drops them, write to the device directly.
- Cash drawer: RJ12 to the receipt printer, kicked by an ESC/POS pulse.
- Ticket printer: Datamax S-Class (and similar) in DPL, on a raw queue
  (`lpr:tix-1`), as in v1. `htx::dpl` ports v1's DPL layout; not yet tried on a
  printer, and not yet wired into the sale flow. Boca
  (FGL) is the alternative if new hardware is bought.
- Wristbands: pre-printed stock, or a thermal wristband printer. To decide (§6).
- Scanner: USB 2D imager that reads phone screens (Zebra DS2208 /
  Honeywell 1470g class), in keyboard-wedge mode.

### 3.7 Naming (rename-safe)

The product name appears in one constant and in the package name only.
Modules stay in the short, neutral `htx::` namespace, and paths stay generic
(`/etc/htx`, `/usr/share/htx`). A repo or product rename touches a handful of
lines.

## 4. What to reuse from v1

| v1 piece | v2 fate |
|---|---|
| `htx::transaction`, `sale`, `ticket`, `charge`, `show`, `db` | Port and generalise; keep the object shapes |
| `pos_*` / `pop_*` Tk widgets | Rewrite in GTK3; keep the screen flow, which was proven at volume |
| `drv_epson_tm88`, `drv_dpl` | Port mostly as is |
| `htx-report*`, `htx-void`, `htx-swaptix` | Port to the new schema |
| `htx-sync` (web↔booth) | Replaced by MariaDB replication + TT sync |
| `cc.pm`, `pop_cc.pm` (X-Charge / keyed cards) | Replaced by Square Terminal |
| Web component | Dropped (TT) |
| Serial ELO touchscreen | Dropped (USB HID touch) |

## 5. Phases

1. **Foundation:** cpanfile, test harness (`prove -l t`), schema v2 (fresh
   install, then versioned schema changes), config format, `htx::http`, logging. CI-free local tests.
   *Done Dec 10th, 2026:* `cpanfile`, `Makefile.PL`, `htx::config`,
   `htx::http`, `htx::schema`, `htx::id`, `share/sql/v2/001-core.sql`, and
   `t/v2/` (`prove -l t/v2`). The database tests run when `HTX_TEST_DSN` is
   set; they pass on MariaDB 10.11. `htx::log` added.
2. **POS skeleton:** GTK3 fullscreen main screen, product grid from DB,
   cart, cash tender, receipt print, drawer kick. Time each step; set a
   latency budget (tap→screen < 50 ms).
   *Started Dec 10th, 2026:* `htx::cart` (sale rules), `htx::pos` (GTK3
   screen), `htx::store` (sale, lines and payments in one transaction,
   about 80 ms per sale on a test box), `bin/htx-pos`. Tested under Xvfb;
   see `doc/pos-skeleton.png`. Next: shift and drawer open/close, void and
   reprint, session picker for timed admissions, receipt printing.
   *Also done:* drawer shifts (open, expected cash, close with over/short),
   voids as reversing sales, `htx::receipt` (ESC/POS bytes with cut and
   drawer kick), `htx::printer` (USB device or TCP 9100), `bin/htx-shift`.
   `htx-pos` prints a receipt after each sale (drawer kick for cash) when
   `[printer] receipt` is set. Not yet tried on a real printer.
3. **Replication:** two-station + home lab on VMs or spare boxes;
   partition and recovery drills.
   *Lab done Dec 10th, 2026:* `tools/htx-replab` runs stations A and B plus
   home on local MariaDB servers with multi-source GTID replication and
   per-station DDL. All 11 checks pass: normal sales, both stations selling
   through a split, convergence after it heals, totals equal everywhere, and
   catch-up after a station restart. Still to do on real hardware: WireGuard
   to home, and replication users with passwords instead of root.
4. **Card payments:** sandbox integration, then a real device.
   *Plug-ins done Dec 10th, 2026:* `htx::card` (base), `htx::card::demo`,
   `htx::card::square` (Terminal checkout, status polling, cancel), and the
   non-blocking card flow on the POS screen.
   *Sandbox verified Dec 10th, 2026:* checkouts against Square's sandbox
   test devices came back as the plug-in expects: approved with a payment
   ID, buyer cancel (`BUYER_CANCELED`), timeout (`TIMED_OUT`), and our own
   cancel of a never-picked-up checkout (`SELLER_CANCELED`). The token can
   come from the farm's existing gpg-sealed store (`access_token_gpg`)
   instead of a plaintext `access_token`. Next: device pairing with a real
   Terminal.
   *Secrets, Dec 10th, 2026:* `htx::secret` serves every plug-in key: plain
   in config (developer only) or gpg-sealed, by default
   `/etc/htx/keys/SECTION-KEY.gpg` opened by `/etc/htx/keys/passphrase`
   (`[secrets] dir`, `[secrets] passphrase`). `bin/htx-seal` seals a key
   with echo off and checks one by length only.
5. **Ticket Tailor:** sync-in, local mirror, scan-and-check-in, capacity feed.
   *Live API checked Dec 10th, 2026 (read-only):* key "HaunTix Integration
   Key" with roles Order manager, Order read-only, Event read-only, personal
   data hidden. Issued tickets carry no start time, so the sync now reads it
   from `GET /events/:id` (`start.iso`); `status` is `valid`/`voided`,
   `checked_in` is the string `true`/`false`; the `event_id` filter and
   cursor paging work. A real sync of two events (40 tickets) into a scratch
   database came out right. No check-in has been POSTed yet: do one test
   check-in, on a ticket Steve picks, before the gate goes live.
   Open: the farm has an event (occurrence) per day, 75+ a season, so
   listing them in `event_ids` is clumsy; sync by series or date range next.
   *Next, agreed Dec 10th, 2026:* gate lookup for a guest without a
   barcode, by holder name, email, order number or ticket number. A hit
   opens the whole order, so a group arriving together is checked in at
   once. Order number is TT's with `or_` in front (`ext_order_id`). Name
   and email lookups need TT's "hide personal data" off for the key and
   holder details kept locally; decide that before building those two.
   *Core done Dec 10th, 2026, as plug-ins:* `htx::online` (base),
   `htx::online::tt` (paged sync, check-ins), `htx::admit` (verdicts ok,
   used, void, wrong day, unknown; every scan recorded), `htx::outbox`,
   `bin/htx-online-sync` (systemd-timer job), and scanner input on the POS
   screen with a green or red banner. Tested against canned API responses;
   TT field names still to confirm against the live API. Next: the
   capacity feed.
6. **Printing:** ticket and wristband formats.
7. **Ops:** shifts, drawer counts, voids, reprints, end-of-day reports,
   accounting export for the farm ledger.
8. **Packaging:** Debian package, station provisioning script, kiosk-mode
   session (auto-login, auto-start, no desktop).
9. **Dress rehearsal:** load test at more than 5 transactions per minute per
   station with real hardware before opening day.

## 6. Open questions

- Wristbands: pre-printed, or printed per sale?
- Station hardware: N100 mini-PC (recommended) vs. Raspberry Pi 5 with SSD.
- Touchscreen model: 15–15.6", HDMI + USB-HID touch; readable in sunlight.
- TT API: can it create orders? (§3.3)
- Square Terminal count and network (Wi-Fi vs. Ethernet in the booth).
- Tax handling per product class.
- Is the old SVN repository (`dev.svn`) recoverable from any backup? If so,
  its 237 revisions could replace the reconstructed pre-2015 history.

## 7. Hardware shopping list (draft, to research)

| Item | Qty | Notes |
|---|---|---|
| Station PC | 3 | N100 mini-PC, 8–16 GB, SSD |
| Touchscreen | 3 | 15.6" HDMI + USB touch |
| Square Terminal | 3 | One per station |
| Receipt printer | 3 | ESC/POS, USB/Ethernet, with drawer port |
| Cash drawer | 3 | RJ12, printer-driven |
| 2D barcode scanner | 3 | Reads phone screens |
| Ticket / wristband printer | 1–3 | Depends on §6 |
| UPS | 1–3 | Booth power is not guaranteed |
