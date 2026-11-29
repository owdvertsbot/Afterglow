# ADR-001: Selection of Flutter & Verified Stable Package Baseline

- **Status:** Approved (Final Pre-Implementation Review — `2026-11-29`, v1.2)
- **Deciders:** Product Owner & Principal Architect
- **Related Documents:** [`TECH_STACK_COMPARISON.md`](file:///home/antigravity/docs/TECH_STACK_COMPARISON.md), [`ARCHITECTURE.md`](file:///home/antigravity/docs/ARCHITECTURE.md), [`PLATFORM_STRATEGY.md`](file:///home/antigravity/docs/PLATFORM_STRATEGY.md)

---

## 1. Context

Afterglow is a personal movie and television companion launching first on **Android** with an architecture supporting future releases on **iOS, Web, Windows, macOS, and Linux**, backed by **Supabase** and maintained by a **solo developer**. Its highest priority is an exceptional, curated, responsive user experience.

---

## 2. Approved Decision & Verified Stable Versions (`2026-11-29`)

We adopt **Flutter (`>=3.50.0` stable; `3.50.0` pre-installed locally, `3.50.1` latest upstream patch) & Dart (`^3.14.0`)** with the following stable, actively maintained package baseline:

- `supabase_flutter: ^2.18.3` *(latest stable; `3.0.0-dev.18` prerelease excluded)*
- `flutter_riverpod: ^3.5.0` *(latest stable; manual `Notifier` / `AsyncNotifier` providers without codegen or experimental imports)*
- `drift: ^2.35.4` + `drift_flutter: ^0.3.1` *(with dev dependencies `drift_dev: ^2.35.3` and `build_runner: ^2.17.1`)*
- `go_router: ^18.1.4` *(latest stable)*
- `flutter_secure_storage: ^11.2.0` *(Android Keystore `RSA OAEP` + `AES-GCM` cipher storage for Supabase session tokens)*
- `cached_network_image: ^4.0.7` *(encapsulated inside `AfterglowImage` with `ResizeImage` decoded memory caps)*

---

## 3. Rationale & Engineering Guardrails

1. **Cohesive Cinema UI & Headless Verification:** Flutter provides unified rendering and layout control for *Ultraviolet Cinema* (*Night Premiere* Dark & *Daylight Iris* Light), an official first-party Supabase SDK, and fast headless unit, SQLite, accessibility, and Golden visual regression tests inside our KVM-less Linux workspace.
2. **Realistic Performance Expectations (No Impeller Silver-Bullet Assumption):** Impeller eliminates first-run shader-compilation hitches via AOT shader precompilation, **but does not guarantee 60fps or 120fps**. Smooth scrolling on mid-range Android hardware requires explicit engineering discipline: `ResizeImage` bitmap decoding limits, granular Riverpod `.select(...)` rebuilds, avoiding heavy `BackdropFilter` blurs inside scrolling lists, and keeping SQLite I/O on Drift's background isolate.
3. **Zero Premature Native Bridges in MVP:** MVP relies on built-in Flutter platform capabilities (`SystemChrome` edge-to-edge, AndroidManifest Predictive Back, `HapticFeedback`, `flutter_secure_storage`, and `supabase_flutter` deep links) rather than introducing custom Kotlin `MethodChannel` bridges or display refresh-rate negotiation before a concrete product requirement exists.
4. **Separate Web Persistence & Caching Evaluation:** Native SQLite (`dart:ffi` POSIX files) and Web SQLite/Wasm (`sqlite3.wasm` + `drift_worker.js` + `OPFS`/`COOP`/`COEP` vs. `IndexedDB` eviction, plus `cached_network_image`'s lack of Web disk caching) have distinct operational constraints and will be validated separately before any Stage 3 Web launch.
