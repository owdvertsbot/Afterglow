# Afterglow — Automated Testing & Quality Verification Strategy

> **Document Status:** Final Pre-Implementation Verification Plan (v1.2 — `2026-11-29`)  
> **Operating Context:** Pragmatic, high-ROI automated testing for a **solo developer**, tuned for our KVM-less Linux workspace (`Flutter 3.50.0` local / `3.50.1` latest stable, `Dart 3.14.0`, `Docker` active).

---

## 1. Six-Layer Verification Architecture

```mermaid
flowchart TD
    Device["Layer 6: Physical Android Profiling (Frame Timing, Memory, TalkBack, Offline)"]
    UI["Layer 5: Headless Widget, Accessibility, 200% Text-Scale & Ultraviolet Cinema Golden Tests"]
    DB["Layer 4: Supabase PostgreSQL Schema, Sync RPC & RLS Suite (Docker + pgTAP)"]
    Edge["Layer 3: Edge Function TMDB Normalisation & Rate-Limit Contract Tests (Deno)"]
    Sync["Layer 2: Local Drift SQLite, Outbox Idempotency & Account-Linking Tests"]
    Domain["Layer 1: Pure Dart Domain Unit Tests (Ratings, Flexible Dates, Progress, Spoilers)"]

    Domain --> Sync --> Edge --> DB --> UI --> Device
```

---

## 2. Mandatory Test Coverage Per Layer

1. **Layer 1 — Pure Domain Unit Tests (`test/core/domain/**`):**
   - `HalfStarRating` (`1..10` integer steps ↔ `0.5★..5.0★`), `FlexibleWatchDate` validation, non-future bounds & chronological sorting (`exact_day`, `year_month`, `year_only`, `unknown_past` with zero fabricated dates), rewatch derivation, `SeriesProgressCalculator` (aired vs. unaired episodes, `Season 0` specials), `SpoilerVisibilityPolicy`, and `MediaWork` title/category resolution (`prefer_original_titles`, `MediaCategoryFilter`).
2. **Layer 2 — Local SQLite (`Drift`), Migrations, Sync & Account-Linking Tests (`test/core/data/**`, `test/core/sync/**`):**
   - Executed against real in-memory and file-backed `sqlite3` (`NativeDatabase`):
     - Local-only (`account_user_id IS NULL`) persistence, `v1 → v2 → v3` schema migrations, composite `(media_type, tmdb_id)` catalogue upsert reconciliation, independent Collection vs. Viewing History membership, auto-status log reconciliation, and partial-unique-index enforcement across simulated cold restarts.
     - `account_user_id IS NULL → New Account` atomic claim and outbox enqueue (including rollback safety on simulated error — Milestone 6).
     - `account_user_id IS NULL → Existing Account` non-destructive union merge vs. keep-separate isolation (Milestone 6).
     - Guarded sign-out detection when `sync_outbox` has pending offline mutations (Milestone 6).
     - Field-level conflict resolution (`rating` on Device A + `is_favourite` on Device B), `server_change_seq` delta pulls, soft-delete tombstones (`deleted_at` / `is_watched = FALSE`), and duplicate `op_id` retry idempotency (Milestone 6).
3. **Layer 3 — Edge Function Contract Tests (`supabase/functions/**/test.ts`):**
   - `deno test` against recorded TMDB fixtures: Movie/TV/Season normalisation, passive `imdb_id`/`tvdb_id` extraction, missing-poster fallbacks, and per-IP/per-JWT rate-limit responses.
4. **Layer 4 — PostgreSQL Schema, RPC & RLS Security Suite (`supabase/tests/*.sql`):**
   - Automated `pgTAP` tests inside Docker proving:
     - `chk_watch_logs_date_precision` rejects mismatched or invalid calendar components (e.g., `31 Feb`, or `year_only` with non-null `watched_day`).
     - Actual RLS policies (`(SELECT auth.uid()) = user_id`) guarantee User A cannot read, update, or delete User B's rows (`0 rows` / denied) and `anon` requests cannot access user tables.
     - `sync_push_batch` advances `server_change_seq` monotonically, deduplicates repeated `op_id` submissions, and bounds extreme future `client_edited_at` values against `server_received_at`.
5. **Layer 5 — Ultraviolet Cinema Design System, Accessibility & Golden Tests (`test/design_system/**`, `test/features/**`):**
   - Dual-theme (*Night Premiere* Dark & *Daylight Iris* Light) Golden snapshots across phone (`412×980`) and wide desktop (`1280×880`) viewports.
   - `200%` text-scaling (`TextScaler.linear(2.0)`) overflow checks across long multilingual titles.
   - `flutter_test` accessibility guidelines (`>= 48×48dp` touch targets, merged card `Semantics`, slider semantics on `HalfStarScrubber`, and `SpoilerGuard` excluding veiled text from screen-reader traversal until revealed).
   - Reduced-motion (`disableAnimations: true`) verification.
6. **Layer 6 — Physical Android Pre-Release Verification:**
   - Real-device profile-mode (`flutter run --profile`) raster/UI frame-time inspection and decoded-bitmap memory audit across 300+ poster grids (since Impeller alone does not guarantee frame budgets), TalkBack walkthrough, Android 15/16 Predictive Back check, and Aeroplane-mode offline test.

---

## 3. Milestone CI Gates

Every milestone must pass before advancing:
1. `dart format --output=none --set-exit-if-changed .`
2. `flutter analyze --fatal-infos --fatal-warnings`
3. `flutter test`
4. `deno lint && deno test` *(from Milestone 3 onward)*
5. `supabase db reset && supabase test db` *(from Milestone 3 onward)*
6. `flutter build apk --release`
