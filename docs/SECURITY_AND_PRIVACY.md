# Afterglow — Security, Privacy & Data-Ownership Architecture

> **Document Status:** Final Pre-Implementation Security & Privacy Specification (v1.2 — `2026-11-29`)  
> **Core Mandate:** Never assume frontend visibility equals backend authorisation. Never expose privileged secrets in client binaries or source control. Never silently discard user data during auth transitions.

---

## 1. Zero-Trust Client & Secret Isolation

1. **Client Contains Only Publishable Configuration:** Client builds include only `SUPABASE_URL` and `SUPABASE_ANON_KEY` (publishable key).
2. **Server-Only Secrets:** `SUPABASE_SERVICE_ROLE_KEY`, database credentials, and `TMDB_API_READ_TOKEN` reside strictly inside Supabase Edge Function encrypted secrets—never in Flutter source code, assets, `--dart-define` client flags, or Git history.
3. **Abuse-Hardened Public Catalogue Gateway:** Because local-only users browse and search without signing in, `catalogue-gateway` accepts `SUPABASE_ANON_KEY` requests for read-only TMDB queries while enforcing per-IP / per-JWT sliding-window rate limits, strict query-parameter validation (`query <= 120 chars`), and Postgres caching—protecting upstream TMDB quotas and hiding `TMDB_API_READ_TOKEN`.

---

## 2. Authentication, Encrypted Token Storage & Safe Data Transitions

1. **PKCE Auth & Deep Links:** Optional cloud account creation/sign-in (`Email OTP / Password / Google OAuth`) enforces **PKCE** via `supabase_flutter`.
2. **Hardware-Backed Session Storage (`AuthAsyncStorage` Verification):**
   - Instead of relying on default `shared_preferences` or spreading the legacy v2 `LocalStorage` API (which is removed in `supabase_flutter` v3 in favour of `AuthAsyncStorage` via `FlutterAuthClientOptions(asyncStorage: ...)`), Afterglow isolates `flutter_secure_storage` (`^11.2.0`) behind a single `getItem`/`setItem`/`removeItem` async storage implementation (`AuthAsyncStorage` when `3.0` reaches stable GA, or bound cleanly to `2.18.x`'s `GotrueAsyncStorage`/session options in Milestone 6).
   - On Android (`API 23+`), `flutter_secure_storage 11.2.0` encrypts credentials using **Android Keystore custom ciphers (`RSA OAEP` key wrapping + `AES-GCM` storage cipher)**, replacing deprecated Jetpack `EncryptedSharedPreferences`. On iOS/macOS it uses Keychain; on Linux `libsecret`; on Windows DPAPI.
3. **Data-Loss Prevention Across Sign-In, Sign-Out & Account Switching:**
   - **No Anonymous Cloud Leaks:** Local-only users (`account_user_id IS NULL` in SQLite) never call `signInAnonymously()`; their library stays 100% on-device until they explicitly choose cloud backup.
   - **Explicit Existing-Account Merge Consent:** Signing into an existing cloud account when `account_user_id IS NULL` contains data prompts the user to choose between *Merge Device Data into Account* or *Switch Without Merging*—never silently overwriting or deleting local records.
   - **Guarded Sign-Out:** Signing out inspects `sync_outbox WHERE account_user_id = currentUserId` first. If unsynced offline mutations exist, the user is warned and offered *Sync Now* or *Export JSON Backup* before clearing the account's device cache.

---

## 3. Cloud Row Level Security (RLS)

Every table in `public` enables and forces RLS (`ENABLE ROW LEVEL SECURITY` + `FORCE ROW LEVEL SECURITY`) in its creation migration:

1. **Simple Permanent-Account Owner Isolation:** Because anonymous sign-ins are disabled and cloud tables store permanent-account data only, all user-owned tables (`user_preferences`, `user_media_entries`, `watch_logs`, `episode_watch_states`, `processed_sync_ops`; `id` on `profiles`) enforce:
   ```sql
   TO authenticated
   USING ((SELECT auth.uid()) = user_id)
   WITH CHECK ((SELECT auth.uid()) = user_id)
   ```
   across `SELECT`, `INSERT`, `UPDATE`, and `DELETE`, tested directly with `pgTAP`. *(Note: `is_anonymous` is a JWT claim—`(SELECT (auth.jwt()->>'is_anonymous')::boolean)`—not an application-table column; an `auth.jwt()` restrictive check is only needed if anonymous auth is ever enabled in the project).*
2. **Read-Only Catalogue Tables:** `media_works`, `external_media_refs`, `media_seasons`, and `media_episodes` grant `SELECT` only (`anon`, `authenticated`), revoking all client write privileges so only `catalogue-gateway` (`service_role`) can upsert canonical metadata. `provider_snapshots` is inaccessible to all client roles.

---

## 4. TMDB Compliance & User Privacy (`GDPR` / Play Data Safety)

1. **TMDB Attribution & Licensing:** Movie Detail, TV Detail, and `Settings → About & Data Sources` display required TMDB attribution and logo. Commercial TMDB licensing is gated before any future revenue/paid tier is introduced.
2. **Data Minimisation:** Zero collection of Contacts, GPS Location, Microphone, or Advertising IDs (`AD_ID`).
3. **User Portability & Erasure:**
   - **Local JSON Export** is available to *both* local-only and cloud-synced users directly from Profile/Settings.
   - **In-App Account Deletion** (`account-delete` Edge Function) permanently deletes the user's `auth.users` record and cascades across all cloud rows while allowing the user to retain or clear local device data explicitly.
4. **PII-Free Diagnostics:** Logs redact auth tokens, email addresses, and user library titles before diagnostic output.
