# HaunTix

A fast, touch-screen point-of-sale and ticketing system for event venues:
haunted attractions, farm festivals, pumpkin patches, corn mazes, and
anything else that sells timed or daily admission at a booth.

HaunTix ran the ticket booths at the Haunted Mines for most of a decade
(2009–2014). Version 2 is a rewrite aimed at general events, starting with
Fall Mountain Farm's fall season.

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
| Online sales | [Ticket Tailor](https://www.tickettailor.com) — HaunTix syncs events, ticket types, orders and issued tickets; no built-in web store |
| Ticket scanning | USB 2D scanner at the POS reads Ticket Tailor QR/barcodes from phones or paper and checks them in |
| Cards | Square Terminal, driven over the Square Terminal API |
| Cash | One cash drawer per station, kicked by the receipt printer |
| Printing | Thermal tickets, receipts, wristbands |
| Data | MariaDB on every station, async multi-source replication between stations, plus an off-site replica |
| Network | Outbound API calls can go through an HTTP(S) proxy |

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
