# Afterglow

Personal cinema, television, and anime companion.

## Milestone 2 Status (`2026-11-29`)

- **Local-First Tracking Foundation (`Drift` / SQLite `v2`):** Offline-ready, zero-account local persistence (`account_user_id IS NULL`) across `media_works`, `user_media_entries`, `watch_logs`, and `user_preferences`, with strict SQLite `CHECK` constraints, partial unique indexes, and `v1 → v2` schema migration.
- **Personal Library, Watchlist & Viewing Logs:**
  - **Watchlist:** Runtime-aware tonight queue (`Recent`, `Shortest`, `Year`, `Title A–Z`), medium/under-2h filters, queue/poster-grid toggle, swipe-left removal with `5s Undo`, and starter picks when empty.
  - **Personal Library:** Collection poster grid & detailed list (`Completed`, `Watching`, `Watchlist`, `Favourites`, `Paused`, `Dropped`) plus a chronological **Viewing Logs** diary.
  - **`0.5–5.0★` Half-Star Ratings:** Exact `1..10` step storage with drag-scrubbing, half-star tap, explicit `Clear`, keyboard arrow support, and screen-reader slider semantics (`HalfStarScrubber`).
  - **Multiple Viewings & Non-Fabricated Dates:** Full rewatch history supporting `Exact Day`, `Month & Year`, `Year Only`, and `Watched in Past` without inventing `Jan 1` dates, cleanly separated from overall title status.
- **Visual System & Navigation:** *Ultraviolet Cinema* (*Night Premiere* `#0A0A0E` Dark & *Daylight Iris* `#F6F6FA` Light) 90/10 semantic tokens, unobstructed `16:9` Hero Spotlight + portrait `2:3` posters, and `GoRouter` 4-tab shell (`Home`, `Search`, `Watchlist`, `Library`) + top-right `Profile` avatar.
- **Documentation:** Start with [`AGENTS.md`](AGENTS.md), [`docs/FRONTEND_UX_MANDATE.md`](docs/FRONTEND_UX_MANDATE.md), [`docs/DATABASE_DESIGN.md`](docs/DATABASE_DESIGN.md), [`docs/DESIGN_SYSTEM_PLAN.md`](docs/DESIGN_SYSTEM_PLAN.md), and [`docs/FEATURE_ROADMAP.md`](docs/FEATURE_ROADMAP.md).
