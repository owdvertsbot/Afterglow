# Afterglow — Cross-Platform & Pragmatic Platform Strategy

> **Document Status:** Final Pre-Implementation Platform Plan (v1.2 — `2026-11-29`)  
> **First Release Target:** Android  
> **Future Expansion Targets:** iOS, Web, Windows, macOS, and Linux

---

## 1. Pragmatic Cross-Platform Architecture

Afterglow keeps domain models, business rules, SQLite persistence, synchronisation logic, and *Ultraviolet Cinema* UI components OS-agnostic without chasing an arbitrary code-sharing percentage metric or introducing speculative platform abstractions before they are needed:

1. **Pure OS-Agnostic Shared Core (`lib/core/`, `lib/features/`):** Zero `dart:io` `Platform.isAndroid` branches or raw plugin channels inside domain, data, or application logic.
2. **Built-In Flutter Platform Capabilities First (Zero Premature Native Bridges in MVP):**
   - **Edge-to-Edge System UI:** Standard `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` + `AnnotatedRegion<SystemUiOverlayStyle>` synced with *Night Premiere* Dark and *Daylight Iris* Light themes.
   - **Android 15/16 Predictive Back:** Standard `android:enableOnBackInvokedCallback="true"` in `AndroidManifest.xml` paired with Flutter `PopScope` guards on unsaved sheets.
   - **Tactile Feedback:** Standard `HapticFeedback.selectionClick()` respecting OS accessibility/vibration settings.
   - **Encrypted Token Storage & Deep Links:** Handled by `flutter_secure_storage` (`^11.2.0`) and `supabase_flutter` (`^2.18.3`, built-in `app_links`).
   - **No Speculative Refresh-Rate Negotiation or Unused Bridges:** Custom Kotlin/Swift native channels (such as Stage 3 **Jetpack Glance** / **WidgetKit** Home-Screen Widgets) will be created **only** when those concrete features enter implementation.

---

## 2. Platform-Specific Considerations Across All Six Targets

### 2.1 Android (MVP Launch Target)
- Targets `compileSdk 36`, `targetSdk 35/36`, `minSdk 26` (Android 8.0+).
- Adaptive launcher icon + Android 13–16 monochrome themed icon asset.
- Responsive navigation layout (`AdaptiveScaffold` for `Home`, `Search`, `Watchlist`, `Library` + top-right `Profile` avatar): Floating Stadium Dock on phones (`<600dp`), switching cleanly to a Left Capsule Rail (`600–1024dp`) and Persistent Sidebar (`>1024dp`).

### 2.2 iOS (Planned Stage 3)
- Interactive full-edge swipe-back route transitions, iOS overscroll physics, Keychain session storage, Sign in with Apple (when third-party OAuth is enabled), and WidgetKit extension.

### 2.3 Web (`Wasm` — Planned Stage 3, Evaluated Separately)
Web behaves fundamentally differently from native mobile/desktop in storage and caching and will undergo dedicated pre-release validation:
- **Web SQLite/Wasm (`sqlite3.wasm` + `drift_worker.js`):** Unlike native POSIX `sqlite3` FFI, Web requires hosting `sqlite3.wasm` and `drift_worker.js` in `web/`, evaluating **Origin Private File System (`OPFS`)** worker support and `COOP`/`COEP` header interactions with cross-origin `image.tmdb.org` requests, and handling fallback to `IndexedDB` (including browser storage-eviction mitigation via `navigator.storage.persist()`).
- **Web Image Caching:** `cached_network_image` (`^4.0.7`) does not provide custom disk caching on Web; `AfterglowImage` relies on standard browser HTTP caching headers on Web.
- **Web UX:** Clean path URLs, browser Back/Forward navigation, hover states, and keyboard focus/shortcuts.

### 2.4 Windows, macOS & Linux Desktop (Planned Stage 4)
- Multi-pane widescreen layouts (`65ch` maximum prose measure alongside persistent sidebar navigation and multi-column poster shelves), mouse wheel/trackpad scroll physics, right-click context menus mirroring mobile long-press quick actions, and full keyboard navigation.

---

## 3. Build & Verification Matrix

| Platform | Compiles on Current Linux Workspace? | Verification & Release Path |
| :--- | :---: | :--- |
| **Android** | **Yes** (`Flutter 3.50.x` + `Android SDK 34–36`) | Local & CI `.apk`/`.aab` builds + headless tests + physical Android hardware profiling. |
| **Web** | **Yes** (`flutter build web --wasm`) | Stage 3 browser/Playwright validation after `OPFS`/`IndexedDB` & CORS audit. |
| **Linux** | **Yes** (`clang`, `cmake`, `ninja`, GTK3) | Native `x86_64` desktop target & fast local desktop smoke testing. |
| **iOS / macOS** | No *(requires Xcode)* | GitHub Actions `macos-latest` runners (Stages 3–4). |
| **Windows** | No *(requires MSVC)* | GitHub Actions `windows-latest` runners (Stage 4). |
