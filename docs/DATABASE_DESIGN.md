# Afterglow — Local-First SQLite, Cloud PostgreSQL & Sync Model

> **Document Status:** Active Local SQLite (`schemaVersion = 3`) & Planned Cloud Sync Specification (v1.3 — `2026-11-29`)
> **Persistence Pair:** Local Device SQLite (`drift` `^2.35.4` + `drift_flutter` `^0.3.1`, implemented in M2/M2.1) ↔ Cloud Supabase PostgreSQL 17 *(pending M3/M6 approval)*
> **Execution Boundary:** Local SQLite tracking tables (`media_works`, `user_media_entries`, `watch_logs`, `user_preferences`) are active on-device; **no cloud databases, Supabase migrations, or remote projects have been created yet.**

---

## 1. Core Data & Synchronisation Design Principles

1. **Local SQLite Is the Primary Interactive Store:** Every screen reads from and writes to local SQLite first. Local user tables use a nullable `account_user_id TEXT NULL` column (`NULL` for local-only device data; canonical 36-char RFC 4122 user UUID when linked to a Supabase account—**never** storing literal `'local'` in a UUID or user-ID column) enforced with SQLite partial unique indexes (`WHERE account_user_id IS NULL` and `WHERE account_user_id IS NOT NULL`).
2. **Derived Counts Over Mutable Counter Columns:** Neither `watch_count` nor `watched_episodes_count` is synced as a blind Last-Write-Wins integer (which loses increments when two devices log viewings offline). Counts and *"Up Next"* pointers are **derived deterministically** from `watch_logs` and `episode_watch_states`.
3. **Honest Historical Dates (Zero Fabricated Timestamps):** Partial memories (`Year Only`, `Month & Year`, `Unknown Past`) are stored as explicit nullable `(watched_year, watched_month, watched_day)` integers guarded by strict `CHECK` constraints and non-future calendar validation—never faking `'2019-01-01'` dates.
4. **Separated Server Change Cursors, Receipt Timestamps & Client Edit Timestamps:** Delta pulls rely on a monotonic server sequence cursor (`server_change_seq BIGINT`), kept strictly separate from `server_received_at` and `client_edited_at`, with soft-delete tombstones (`deleted_at` / `is_watched = FALSE`) propagating removals across devices.
5. **Simple Permanent-Account Cloud RLS:** Because Afterglow's local-first model uses permanent accounts only for cloud data (anonymous sign-ins disabled), cloud user tables enforce a clean `(SELECT auth.uid()) = user_id` check tested directly in `pgTAP`.

---

## 2. Conceptual Entity-Relationship Model (MVP)

```mermaid
erDiagram
    AUTH_USERS ||--|| PROFILES : "1:1 cloud account (optional until sign-in)"
    PROFILES ||--|| USER_PREFERENCES : "syncs preferences"

    MEDIA_WORKS ||--o{ EXTERNAL_MEDIA_REFS : "maps tmdb (+ passive imdb/tvdb)"
    MEDIA_WORKS ||--o{ MEDIA_SEASONS : "contains seasons"
    MEDIA_SEASONS ||--o{ MEDIA_EPISODES : "contains episodes"
    MEDIA_WORKS ||--o{ PROVIDER_SNAPSHOTS : "server TTL cache"

    PROFILES ||--o{ USER_MEDIA_ENTRIES : "library status, favourite & 0.5-5.0 rating"
    MEDIA_WORKS ||--o{ USER_MEDIA_ENTRIES : "tracked in"

    PROFILES ||--o{ WATCH_LOGS : "multiple viewings, rewatches & flexible dates"
    MEDIA_WORKS ||--o{ WATCH_LOGS : "logged in"
    MEDIA_EPISODES |o--o{ WATCH_LOGS : "optional episode rewatch log"

    PROFILES ||--o{ EPISODE_WATCH_STATES : "episode completion + tombstones"
    MEDIA_EPISODES ||--o{ EPISODE_WATCH_STATES : "tracked in"
```

---

## 3. Detailed Table & Constraint Specifications

### 3.1 Canonical Catalogue Tables (Cloud PostgreSQL + Mirrored Local Cache)

| Table | Key Columns & Types | Important Constraints & Notes |
| :--- | :--- | :--- |
| `media_works` | `id UUID PK`, `media_type TEXT CHECK (media_type IN ('movie', 'tv'))`, `tmdb_id INT NOT NULL`, `title TEXT NOT NULL`, `original_title TEXT`, `original_language CHAR(2)`, `release_year SMALLINT`, `first_air_date DATE`, `status TEXT`, `runtime_minutes SMALLINT`, `season_count SMALLINT`, `episode_count INT`, `poster_path TEXT`, `poster_thumbhash TEXT NULL`, `backdrop_path TEXT`, `backdrop_thumbhash TEXT NULL`, `genres TEXT[]`, `origin_countries CHAR(2)[]`, `updated_at TIMESTAMPTZ` | `UNIQUE (media_type, tmdb_id)`. Local upserts reconcile by composite `(media_type, tmdb_id)` first so metadata refreshes preserve existing local `media_works.id` foreign-key references across `user_media_entries` and `watch_logs`. `*_thumbhash` columns are nullable and unused (`NULL`) until/unless server-side `ThumbHash` encoding is enabled post-M1. |
| `external_media_refs` | `work_id UUID FK`, `provider TEXT`, `external_id TEXT`, `media_scope TEXT`, `updated_at TIMESTAMPTZ` | `PRIMARY KEY (provider, external_id, media_scope)`. Stores `'tmdb'` plus passive `'imdb'` / `'tvdb'` IDs from TMDB `external_ids`. |
| `media_seasons` | `id UUID PK`, `work_id UUID FK`, `season_number INT NOT NULL`, `title TEXT`, `episode_count INT`, `poster_path TEXT`, `air_date DATE`, `updated_at TIMESTAMPTZ` | `UNIQUE (work_id, season_number)`. `season_number = 0` represents Specials (excluded from main-story completion percentage by default). |
| `media_episodes` | `id UUID PK`, `work_id UUID FK`, `season_id UUID FK`, `tmdb_episode_id INT NOT NULL`, `season_number INT NOT NULL`, `episode_number INT NOT NULL`, `title TEXT`, `overview TEXT`, `air_date DATE`, `runtime_minutes SMALLINT`, `still_path TEXT`, `still_thumbhash TEXT NULL`, `updated_at TIMESTAMPTZ` | `UNIQUE (work_id, tmdb_episode_id)` and `UNIQUE (season_id, episode_number)`. Keying `tmdb_episode_id` protects episode watch states if TMDB adjusts episode numbers inside an airing season! |
| `provider_snapshots` | `work_id UUID FK`, `provider TEXT`, `locale TEXT`, `payload JSONB`, `fetched_at TIMESTAMPTZ`, `expires_at TIMESTAMPTZ` | Cloud-only TTL cache for extended cast/crew payloads; denied to client roles. |

---

### 3.2 User-Owned Tracking Tables (Cloud `user_id UUID NOT NULL` ↔ Local `account_user_id TEXT NULL`)

**Local SQLite Ownership Type Safety:** Cloud PostgreSQL tables use `user_id UUID NOT NULL REFERENCES auth.users(id)`. Local Drift SQLite tables use a surrogate `local_id INTEGER PRIMARY KEY AUTOINCREMENT` plus `account_user_id TEXT NULL` (`NULL` = local-only data; non-null = 36-char RFC 4122 account UUID, validated by `CHECK (account_user_id IS NULL OR length(account_user_id) = 36)`), paired with two SQLite partial unique indexes per table (`WHERE account_user_id IS NULL` and `WHERE account_user_id IS NOT NULL`) so `NULL != NULL` semantics never allow duplicate local entries.

#### 1. `profiles` & `user_preferences`
- **`profiles`** *(Cloud only)*: `id UUID PK REFERENCES auth.users(id) ON DELETE CASCADE`, `display_name TEXT`, `created_at TIMESTAMPTZ`, `updated_at TIMESTAMPTZ`.
- **`user_preferences`** *(Local + Cloud)*:
  - Cloud: `user_id UUID PK` · Local: `local_id INTEGER PK`, `account_user_id TEXT NULL` *(partial unique indexes ensuring at most 1 local-only row and 1 row per `account_user_id`)*
  - `theme_mode TEXT DEFAULT 'dark' CHECK (theme_mode IN ('system', 'dark', 'light'))` *(defaults to `'dark'` — *Night Premiere* — on first launch; `'light'` — *Daylight Iris* — and `'system'` are user-selectable)*
  - `prefer_original_titles BOOLEAN DEFAULT FALSE`
  - `hide_unwatched_episode_spoilers BOOLEAN DEFAULT TRUE`
  - `preferred_metadata_locale TEXT DEFAULT 'en-US'`
  - `client_edited_at TIMESTAMPTZ NOT NULL`, `server_received_at TIMESTAMPTZ NOT NULL`, `server_change_seq BIGINT GENERATED ALWAYS AS IDENTITY` *(Cloud)*

#### 2. `user_media_entries` (Personal Library Collection, Watchlist, Favourites & Half-Star Rating)
- Cloud: `user_id UUID NOT NULL`, `work_id UUID NOT NULL` — **`PRIMARY KEY (user_id, work_id)`** *(Local: `local_id INTEGER PK`, `account_user_id TEXT NULL`, `work_id TEXT NOT NULL` + partial unique indexes)*
- `status TEXT NULL CHECK (status IN ('watchlist', 'watching', 'completed', 'paused', 'dropped'))` *(nullable so a user can rate or favourite a film even without setting a formal status if desired, or transition cleanly)*
- `is_status_auto_from_log BOOLEAN NOT NULL DEFAULT FALSE`, `status_prior_to_auto_log TEXT NULL CHECK (status_prior_to_auto_log IS NULL OR status_prior_to_auto_log IN ('watchlist'))` *(local SQLite `schemaVersion = 3` provenance columns allowing deleting the sole viewing log that auto-derived a movie's `completed` or TV series' `watching` status to reconcile back to `NULL` or `'watchlist'` without clobbering explicit user status choices)*
- `is_favourite BOOLEAN NOT NULL DEFAULT FALSE`
- `rating_steps SMALLINT NULL CHECK (rating_steps BETWEEN 1 AND 10)` *(`1 = 0.5★` .. `10 = 5.0★`; exact integer arithmetic)*
- `deleted_at TIMESTAMPTZ NULL` *(soft-delete tombstone when removed from active Collection; **independent of `watch_logs`**, so removing an item from Collection leaves historical viewing logs intact in the Viewing Diary)*
- `added_at TIMESTAMPTZ NOT NULL`, `completed_at TIMESTAMPTZ NULL`
- `status_client_edited_at TIMESTAMPTZ NOT NULL`, `favourite_client_edited_at TIMESTAMPTZ NOT NULL`, `rating_client_edited_at TIMESTAMPTZ NOT NULL` *(per-field client edit timestamps)*
- `server_received_at TIMESTAMPTZ NOT NULL`, `server_change_seq BIGINT GENERATED ALWAYS AS IDENTITY` *(Cloud monotonic pull cursor)*

#### 3. `watch_logs` (Multiple Viewings, Rewatches & Non-Fabricated Dates)
- `id UUID PK` *(client-generated `UUIDv7`, stored as 36-char UUID `TEXT` in SQLite)*
- Cloud: `user_id UUID NOT NULL` *(Local: `account_user_id TEXT NULL`)*, `work_id UUID NOT NULL`, `episode_id UUID NULL REFERENCES media_episodes(id)`
- `date_precision TEXT NOT NULL CHECK (date_precision IN ('exact_day', 'year_month', 'year_only', 'unknown_past'))`
- `watched_year SMALLINT NULL CHECK (watched_year BETWEEN 1888 AND 2100)`
- `watched_month SMALLINT NULL CHECK (watched_month BETWEEN 1 AND 12)`
- `watched_day SMALLINT NULL CHECK (watched_day BETWEEN 1 AND 31)`
- `is_rewatch_override BOOLEAN NULL` *(optional manual override when a user logs their first entry in Afterglow for a film they know they already saw years earlier; otherwise `is_rewatch` is derived chronologically from earlier non-deleted logs for the same `work_id`)*
- `rating_steps_at_log SMALLINT NULL CHECK (rating_steps_at_log BETWEEN 1 AND 10)`
- `deleted_at TIMESTAMPTZ NULL` *(tombstone for deleted log entries)*
- `client_edited_at TIMESTAMPTZ NOT NULL`, `server_received_at TIMESTAMPTZ NOT NULL`, `server_change_seq BIGINT GENERATED ALWAYS AS IDENTITY` *(Cloud)*
- **Strict Non-Fabricated Date Integrity Constraint:**
  ```sql
  CONSTRAINT chk_watch_logs_date_precision CHECK (
    (date_precision = 'exact_day' AND watched_year IS NOT NULL AND watched_month IS NOT NULL AND watched_day IS NOT NULL
      AND make_date(watched_year, watched_month, watched_day) IS NOT NULL) OR
    (date_precision = 'year_month' AND watched_year IS NOT NULL AND watched_month IS NOT NULL AND watched_day IS NULL) OR
    (date_precision = 'year_only' AND watched_year IS NOT NULL AND watched_month IS NULL AND watched_day IS NULL) OR
    (date_precision = 'unknown_past' AND watched_year IS NULL AND watched_month IS NULL AND watched_day IS NULL)
  )
  ```

#### 4. `episode_watch_states` (TV Season & Episode Progress)
- Cloud: `user_id UUID NOT NULL`, `work_id UUID NOT NULL`, `episode_id UUID NOT NULL` — **`PRIMARY KEY (user_id, episode_id)`** *(Local: `local_id INTEGER PK`, `account_user_id TEXT NULL`, `work_id TEXT NOT NULL`, `episode_id TEXT NOT NULL` + partial unique indexes)*
- `is_watched BOOLEAN NOT NULL DEFAULT TRUE` *(explicit `FALSE` acts as the sync tombstone when an episode is unchecked!)*
- `first_watched_at TIMESTAMPTZ NULL`, `last_watched_at TIMESTAMPTZ NULL`
- `client_edited_at TIMESTAMPTZ NOT NULL`, `server_received_at TIMESTAMPTZ NOT NULL`, `server_change_seq BIGINT GENERATED ALWAYS AS IDENTITY` *(Cloud)*
- **How TV Progress & *"Up Next"* Work:**
  - *Season Progress:* `COUNT(ews.is_watched = TRUE) / COUNT(me.id WHERE air_date <= CURRENT_DATE)` for each season (`season_number > 0`). Unaired future episodes never penalise an up-to-date viewer.
  - *Up Next Episode:* First aired episode in `(season_number > 0, episode_number ASC)` after the user's highest watched `(season_number, episode_number)` (falling back to `S01E01` when `status = 'watching'` with `0` watched episodes).

#### 5. Local-Only `sync_outbox` Table (`Drift` SQLite Only)
- `seq INTEGER PRIMARY KEY AUTOINCREMENT`
- `op_id TEXT NOT NULL UNIQUE` *(36-char `UUIDv7` idempotency key sent to server RPC)*
- `account_user_id TEXT NOT NULL CHECK (length(account_user_id) = 36)` *(only populated for authenticated cloud accounts; never `'local'`)*
- `entity_type TEXT NOT NULL` (`'preferences'`, `'media_entry'`, `'watch_log'`, `'episode_state'`)
- `entity_key TEXT NOT NULL` *(enables safe coalescing of rapid consecutive offline edits on the same entity)*
- `work_tmdb_ref TEXT NULL` *(JSON `{media_type, tmdb_id}` safety fallback)*
- `payload_json TEXT NOT NULL`
- `attempt_count INT NOT NULL DEFAULT 0`, `next_retry_at INT NULL`, `last_error TEXT NULL`, `created_at INT NOT NULL`

---

## 4. Separating Sync Timestamps, Change Cursors & Clock-Skew Handling

To avoid conflating pull cursors with edit ordering, Afterglow separates three distinct concepts on every synced cloud table:

1. **`server_change_seq` (`BIGINT GENERATED ALWAYS AS IDENTITY` — Monotonic Server Change Cursor):**
   - Assigned strictly by PostgreSQL when a row is inserted or updated on the server (`sync_push_batch` re-generates/advances the sequence value on `ON CONFLICT DO UPDATE`).
   - Used **exclusively** for incremental delta pulls (`WHERE user_id = (SELECT auth.uid()) AND server_change_seq > :last_seen_seq ORDER BY server_change_seq ASC`). Because it is a server-generated monotonic integer sequence, client clock skew and same-millisecond transaction ties can never cause a device to miss remote updates.
2. **`server_received_at` (`TIMESTAMPTZ` — Server Receipt Timestamp):**
   - Set to server `now()` when the mutation batch reaches Supabase; used for operational auditing, tombstone retention (`90 days`), and bounding implausible client timestamps.
3. **`client_edited_at` (`TIMESTAMPTZ` — Client Edit Timestamp):**
   - Recorded from the device's clock when the user makes the edit locally (including per-field `status_client_edited_at`, `favourite_client_edited_at`, `rating_client_edited_at` on `user_media_entries`).
4. **How Clock Skew Is Actually Handled (And What Is *Not* Guaranteed):**
   - **Independent edits avoid timestamp races altogether:** Append-only `watch_logs` (`UUIDv7`), per-episode `episode_watch_states`, and separate field timestamps on `user_media_entries` mean rating a film on Device A while favouriting it on Device B preserves both changes regardless of clock skew.
   - **Same-field offline conflict heuristic:** When two devices edit the *exact same field* offline before syncing, `sync_push_batch` compares bounded `client_edited_at` (`LEAST(incoming_client_edited_at, server_received_at + interval '5 minutes')`), breaking exact ties with `server_received_at`.
   - **Explicit Limitation:** Clamping future timestamps **only** prevents a misconfigured device clock (e.g., set to year `2030`) from creating a "sticky future timestamp" that blocks later edits; **it does NOT guarantee the true real-world chronological order of offline edits** when one device's clock is behind or skewed within normal drift.
5. **Idempotent Retries & Local-to-Account Merge (`account_user_id IS NULL` → `U1`):**
   - `sync_push_batch` records processed `op_id` UUIDs in `processed_sync_ops (user_id, op_id, processed_at)` so retrying a timed-out batch is strictly idempotent.
   - When merging local-only rows (`account_user_id IS NULL`) into an existing account `U1`: `is_favourite` uses `local OR cloud`, `rating_steps` keeps non-null (or newer bounded `rating_client_edited_at`), `watch_logs` unions distinct logs, and `episode_watch_states` unions watched episodes.

---

## 5. Cloud Row Level Security (RLS) Policies

Every table in `public` has `ENABLE ROW LEVEL SECURITY` and `FORCE ROW LEVEL SECURITY` applied in its creation migration. Because Afterglow's local-first model uses **permanent accounts only** for cloud data (anonymous sign-ins disabled in Supabase Auth), user-table policies keep the owner check clean and direct:

| Table | `SELECT` Policy | `INSERT` / `UPDATE` / `DELETE` Policy |
| :--- | :--- | :--- |
| `profiles` | `TO authenticated USING ((SELECT auth.uid()) = id)` | `INSERT` / `UPDATE` `TO authenticated` with `(SELECT auth.uid()) = id` |
| `user_preferences`, `user_media_entries`, `watch_logs`, `episode_watch_states`, `processed_sync_ops` | `TO authenticated USING ((SELECT auth.uid()) = user_id)` | `TO authenticated USING ((SELECT auth.uid()) = user_id) WITH CHECK ((SELECT auth.uid()) = user_id)` |
| `media_works`, `external_media_refs`, `media_seasons`, `media_episodes` | `TO anon, authenticated USING (true)` *(read-only public catalogue)* | **Denied to client roles.** Mutated solely by `catalogue-gateway` (`service_role`). |
| `provider_snapshots` | **Denied to all client roles** | Server `service_role` only. |

*Note on `is_anonymous`:* In Supabase Auth, `is_anonymous` is a **JWT claim** accessed via `(SELECT (auth.jwt()->>'is_anonymous')::boolean)`—**not** a column on `public` application tables. Because anonymous sign-ins are not enabled in Afterglow, this JWT check is unnecessary today; if anonymous auth were ever enabled for another feature in the future, a `RESTRICTIVE` policy checking `COALESCE((SELECT (auth.jwt()->>'is_anonymous')::boolean), false) IS FALSE` would be added and tested in `pgTAP`.

---

## 6. Identified Data-Integrity Risks & Concrete Mitigations

| Data-Integrity Risk | Severity | Engineered Mitigation |
| :--- | :---: | :--- |
| **1. Unordered Clocks on Concurrent Same-Field Offline Edits** | Medium | `server_change_seq` guarantees lossless delta pulls regardless of clock skew. Future-timestamp bounding prevents permanent "year 2030" row lockouts, while acknowledging that true chronological ordering between two skewed offline clocks editing the exact same field cannot be proven without vector clocks/manual prompts. |
| **2. Missing Cloud `media_works` Foreign Key During Offline Sync** | High | Every title added locally originated from `catalogue-gateway` (which persists `media_works.id` in cloud Postgres first). As defence-in-depth, `sync_outbox` retains `work_tmdb_ref` (`{media_type, tmdb_id}`): if a `work_id` is ever missing on server, sync re-hydrates `media_works` via `catalogue-gateway` before pushing the user row. |
| **3. TMDB Airing-Season Changes (New Episodes Added or Renumbered)** | Medium | `media_episodes` keys `UNIQUE (work_id, tmdb_episode_id)` rather than fragile `(season, episode_number)` alone, and series progress is computed dynamically from watched episodes rather than freezing `status` irreversibly. |
| **4. Tombstone Growth Over Multi-Year Usage** | Low | Soft-deleted rows (`deleted_at < server_received_at - interval '90 days'`) can be compacted periodically; any device reconnecting with a stale cursor older than `90 days` triggers a full-table reconciliation pull instead of an incremental delta pull. |
| **5. Interrupted App Process During Account Merge** | High | The entire `account_user_id IS NULL → U1` merge + `sync_outbox` enqueue executes inside a **single atomic SQLite transaction**. If the OS kills the app mid-merge, SQLite rolls back cleanly to the intact local-only state for safe retry. |
