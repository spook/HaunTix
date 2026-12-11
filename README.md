# HaunTix

A fast, touch-screen point-of-sale and ticketing system for event venues:
haunted attractions, farm festivals, pumpkin patches, corn mazes, and
anything else that sells timed or daily admission at a booth.

> **Status:** v2 is in planning. Nothing in `main` runs yet as a v2 system.
> The working v1 (Perl/Tk) is preserved at tag [`v1.0`](../../tree/v1.0).
> See [PLAN.md](PLAN.md) for the roadmap.

## Goals

- **Fast.** At least 4–5 complete transactions per minute per station, with
  the UI never the bottleneck.
- **Easy.** Seasonal staff learn it in minutes. Big touch targets, few screens.
- **Keeps selling offline.** Each station has its own local database; a
  network drop never stops a sale.
- **General.** Venues, events, products and prices are data, not code.

## What v2 does

| Area | Approach |
|---|---|
| Booth sales | Fullscreen GTK3 touch UI (Perl, `libgtk3-perl`) |
| Online sales | Plug-ins for online ticketing services, starting with [Ticket Tailor](https://www.tickettailor.com): issued tickets sync into a local copy, and check-ins go back. No built-in web store. |
| Ticket scanning | USB 2D scanner at the POS reads online tickets (phone or paper) and checks them in |
| Cards | Payment-gateway plug-ins, starting with a Square Terminal driven over the Square Terminal API |
| Cash | One cash drawer per station, kicked by the receipt printer |
| Printing | Thermal tickets, receipts, wristbands |
| Data | MariaDB on every station, async multi-source replication between stations, plus an off-site replica |
| Network | Outbound API calls can go through an HTTP(S) proxy |
| Secrets | API keys and tokens are gpg-sealed at rest in `/etc/htx/keys` (`[secrets] dir`), opened by a passphrase file there; `bin/htx-seal` seals them. Setup: `perldoc bin/htx-seal`, `perldoc htx::secret` |

## Repository layout

```
bin/        Programs: POS, accounting, reports, utilities
lib/        Perl modules (htx::*)
t/          Tests
share/      SQL schema and seed data, sounds, images
etc/        Example configuration
debian/     Debian packaging
doc/        Documentation; doc/v1/ holds the original design and install notes
contrib/    One-off scripts from past seasons
```

## History

The original code lived in Subversion from 2009 to 2014. That repository is
lost, so the history before 2015 here was rebuilt from the release packages
that survived (0.1–0.9, plus an early prototype and a web snapshot). Commit
dates are the package build dates, and commit messages come from the Debian
changelog. Credentials in those old configs have been blanked.

## License

MIT. See [LICENSE](LICENSE).
