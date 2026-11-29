# Afterglow — Frontend Technology Stack & Verified Package Audit

> **Document Status:** Final Pre-Implementation Audit (v1.2 — Verified `2026-11-29`)  
> **Decision Record:** [`docs/decisions/ADR-001-frontend-framework.md`](file:///home/antigravity/docs/decisions/ADR-001-frontend-framework.md)  
> **Approval Status:** Flutter stack approved; stable package versions, breaking changes, and platform caveats verified against `pub.dev` and official Flutter release archives.

---

## 1. Environment & SDK Baseline (`2026-11-29`)

- **Local Workspace SDK (`/opt/flutter`):** `Flutter 3.50.0` (channel `stable`, released `2026-11-09`) with `Dart 3.14.0`.
- **Latest Upstream Stable Patch:** `Flutter 3.50.1` (released `2026-11-19`) with `Dart 3.14.0`.
  - *SDK Compatibility Policy:* Constrain `pubspec.yaml` to `sdk: ^3.14.0` and `flutter: ">=3.50.0"`, which works immediately on the pre-installed `3.50.0` toolchain and aligns seamlessly with `3.50.1` in CI or local patch updates without breaking changes.
- **Host Tooling & Constraints:** Linux `x86_64`, `Android SDK 34–36` (`build-tools 33–35`), `OpenJDK 21`, `Gradle`, `Node.js 22`, `Clang/CMake/Ninja`, `Chrome/Playwright`, and active `Docker` daemon. Hardware virtualisation (`/dev/kvm`) is absent in this cloud VM, so daily automated verification uses headless `flutter test` (unit, in-memory SQLite, widget, accessibility, Golden snapshots), local Docker `supabase test db`, and APK/AAB build checks, paired with physical Android hardware for real-device profiling.

---

## 2. Framework Evaluation Summary

| Evaluation Criterion | Flutter (3.50.x) | Kotlin Multiplatform (CMP) | React Native (New Arch) | Tauri v2 + Web Stack |
| :--- | :---: | :---: | :---: | :---: |
| **Custom Editorial UI/UX Control** | **Strongest** | Very Strong | Moderate | Strong (Web/Desktop) |
| **Gesture & Scroll Responsiveness** | **Very Strong** | **Very Strong** | Moderate | Limited on Mobile WebView |
| **Android Production Quality** | **Very Strong** | **Native First-Party** | Good with tuning | Weakest (System WebView) |
| **iOS, Web & 3-Desktop Reach** | **All 6 Stable** | Web Wasm Beta; JVM size | No official Linux | All 6 via Rust + WebView |
| **Supabase SDK Maintenance** | **Official (`supabase.io`)** | Community (`supabase-kt`) | **Official (`supabase-js`)** | **Official (`supabase-js`)** |
| **Solo-Developer Maintainability & Testing** | **Strongest** | Moderate (multi-target Gradle) | High upgrade churn | Good (Web/Desktop) |

*Note on Rendering Performance:* Flutter uses **Impeller** by default across Android (API 29+), iOS, and Desktop, precompiling shaders ahead of time to eliminate legacy Skia first-run shader compilation hitches. **Impeller does not guarantee 60fps or 120fps**—sustained frame rates still depend on disciplined widget rebuild boundaries, avoiding stacked `BackdropFilter` / `saveLayer` passes in scrolling lists, capping decoded image dimensions (`ResizeImage`), and offloading heavy work from the UI isolate.

---

## 3. Corrected Stable Package Matrix (Verified `2026-11-29`)

Every package below was re-audited directly against `pub.dev` release feeds on `2026-11-29` to confirm its **exact current stable version**, minimum Dart SDK constraint, active maintenance, and transitive dependency compatibility:

| Role | Package | Verified Current Stable | Min Dart SDK | Publisher & Maintenance | Compatibility, Breaking-Change & Platform Notes |
| :--- | :--- | :--- | :---: | :--- | :--- |
| **Backend Client** | `supabase_flutter` | **`^2.18.3`** | `3.9` | `supabase.io` (Official, Active) | Latest stable release (`3.0.0-dev.18` is a prerelease and **must not** be used until GA). Includes `app_links` internally for auth redirects. *Session storage API note:* `3.0` removed legacy `LocalStorage` (`localStorage:`) in favour of `AuthAsyncStorage` (`getItem`/`setItem`/`removeItem`) via `FlutterAuthClientOptions(asyncStorage: ...)`, whereas `2.18.3` exposes `GotrueAsyncStorage` (`pkceAsyncStorage:`) alongside v2's `FlutterAuthClientOptions`. Isolate `FlutterSecureStorage` behind that 3-method async storage interface when Auth is wired in Milestone 6. |
| **State & DI** | `flutter_riverpod` | **`^3.5.0`** | `3.12` | `dash-overflow.net` (Active) | Latest stable (`2026-11-06`, superseding `3.4.3` / `3.4.2`). **Breaking/Dependency Check:** `3.5.0` migrated internal Material references to Flutter's standalone `material_ui` (`^1.11.1`) package—matching `go_router 18.1.4` and `cached_network_image 4.0.7` which also depend on `material_ui`. Used with manual `Notifier` / `AsyncNotifier` providers (avoiding `riverpod_generator` codegen overhead and `riverpod/experimental/*` APIs). |
| **Local SQLite ORM** | `drift` + `drift_flutter` | **`^2.35.4`** + **`^0.3.1`** | `3.10` | `simonbinder.eu` (Active, Nov 2026) | Paired with dev dependencies **`drift_dev: ^2.35.3`** and **`build_runner: ^2.17.1`**. `drift_flutter` configures native `sqlite3` FFI (`getApplicationDocumentsDirectory()`) across Android/iOS/Desktop. *Constraint:* `drift_flutter` depends on `sqlite3_flutter_libs` and cannot be mixed with `sqlcipher_flutter_libs` without native overrides. **Web SQLite/Wasm differs significantly from native SQLite** (see Section 4). |
| **Routing** | `go_router` | **`^18.1.4`** | `3.12` | `flutter.dev` (Official, Nov 2026) | Supersedes `18.1.3`. Considered feature-complete by the Flutter team, focused on stability and bug fixes. Supports `StatefulShellRoute`, deep links, and `PopScope` Predictive Back handling. |
| **Encrypted Token Storage** | `flutter_secure_storage` | **`^11.2.0`** | `>=3.3` | `steenbakker.dev` (Verified, Sept 2026) | **Cipher Correction:** Official v10/v11 deprecated Jetpack `EncryptedSharedPreferences` in favour of custom Android Keystore ciphers (**`RSA OAEP` key cipher + `AES-GCM` storage cipher** by default on Android API 23+), Keychain on iOS/macOS, `libsecret` on Linux, and DPAPI on Windows. |
| **Image Disk Cache** | `cached_network_image` | **`^4.0.7`** | `>=3.3` | `baseflow.com` (Verified, Nov 2026) | Wrapped strictly inside Afterglow's `AfterglowImage` widget (`ResizeImage` decoded RAM cap + TMDB responsive width selection). **Web Caveat:** Officially provides minimal Web support with **no custom disk cache on Web** (relying on browser HTTP cache). |

### Important Note on `material_ui` (`^1.11.1`) in Flutter 3.50+
In Flutter 3.50, `material_ui` (`^1.11.1`) and `cupertino_ui` exist as standalone packages alongside legacy `package:flutter/material.dart`. Because `go_router ^18.1.4`, `flutter_riverpod ^3.5.0`, and `cached_network_image ^4.0.7` depend on `material_ui`, Milestone 1 scaffolding will verify clean `ThemeData` and `MaterialLocalizations` resolution (using consistent imports or `MaterialUiCompatibilityBridge` if any subtree touches legacy `package:flutter/material.dart`).

---

## 4. Separate Evaluation: Native SQLite vs. Web SQLite/Wasm

Native SQLite and Web SQLite/Wasm **must not** be treated as drop-in identical runtimes:

| Dimension | Native Platforms (`Android`, `iOS`, `Linux`, `macOS`, `Windows`) | Web Platform (`Flutter Web Wasm`) |
| :--- | :--- | :--- |
| **Engine & Filesystem** | Bundled C `libsqlite3` via `dart:ffi` reading/writing a standard POSIX file in the app's private documents directory (`WAL` mode, background `Isolate`). | Requires manually hosting compiled **`sqlite3.wasm`** and **`drift_worker.js`** static assets inside `web/`. |
| **Browser Storage Backends & Headers** | Deterministic OS disk persistence; immune to browser cache clearing. | Optimal **Origin Private File System (`OPFS`)** runs inside dedicated Web Workers; multi-tab `SharedArrayBuffer` modes require `Cross-Origin-Opener-Policy` (`COOP`) and `Cross-Origin-Embedder-Policy` (`COEP`) headers—which can block cross-origin TMDB CDN images (`image.tmdb.org`) unless `COEP: credentialless` or proxy headers are verified. Without OPFS, Drift falls back to **`IndexedDB`** with slower I/O and single-tab coordination nuances. |
| **Eviction & Persistence Risk** | Retained until app uninstall or explicit user clear-data. | Browser storage is subject to quota pressure/eviction (especially Safari ITP / private browsing) unless `navigator.storage.persist()` is granted and cloud sync is active. |

**Architectural Decision:** Optimise MVP cleanly for **Android native SQLite (`sqlite3` FFI)** without adding speculative Web worker shims today. When Web enters active development in Stage 3, run a dedicated spike testing `drift_worker.js`, `OPFS` vs. `IndexedDB` fallback, multi-tab locking, and TMDB image CORS/COEP compatibility.

---

## 5. Pragmatic Android Integration (No Premature Native Bridges)

Shared business logic, domain models, and repositories remain 100% OS-agnostic Dart, without targeting an arbitrary shared-code percentage metric. Equally important for solo maintainability:
- **Zero Custom Native MethodChannels in MVP:** Standard Flutter 3.50 APIs and manifest settings already cover MVP Android needs—edge-to-edge display (`SystemChrome.setEnabledSystemUIMode`), Android 15/16 Predictive Back (`android:enableOnBackInvokedCallback="true"` + `PopScope`), tactile ticks (`HapticFeedback`), encrypted session storage (`flutter_secure_storage`), and auth deep links (`supabase_flutter`'s built-in `app_links`).
- **No Speculative Refresh-Rate Channels or Unbuilt Widget Bridges:** Android's choreographer naturally schedules frames at the display's active refresh rate on modern devices without custom Kotlin display-mode plugins unless profiling reveals a concrete OEM quirk. Native Kotlin bridges (e.g., Jetpack Glance Home-Screen Widgets) will be introduced **only** in the post-MVP milestone that actually ships those features.
