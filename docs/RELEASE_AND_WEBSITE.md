# Afterglow — Official Website, Android Signing & Automated Release Guide

> **Document Status:** Active Production Release & Distribution Specification (`2026-11-29`)
> **Official Website URL:** `https://owdvertsbot.github.io/Afterglow/`
> **Canonical Distribution Source:** GitHub Releases (`https://github.com/owdvertsbot/Afterglow/releases`)

---

## 1. Architecture Overview

Afterglow separates its public distribution website and release automation cleanly from the Flutter application layers (`lib/`):

```mermaid
flowchart LR
    Tag["Developer pushes SemVer tag (git push origin v1.0.0)"] --> Verify["Job 1: Format, Analyze & Full Flutter Test Gate"]
    Verify --> Build["Job 2: Signed Release APK + apksigner Audit + SHA-256"]
    Build --> GHRelease["GitHub Release (APK + .sha256 + Release Notes)"]
    GHRelease --> Pages["Job 3: Rebuild release-manifest.json & Deploy GitHub Pages"]
    MainPush["Website / Screenshot updates on main"] --> Pages
```

- **Website Source (`website/src/`):** Pure semantic HTML5, *Ultraviolet Cinema* CSS (`styles.css`), and progressive ES module hydration (`app.js`) with zero third-party frameworks, zero analytics trackers, and zero duplicate binary assets in Git.
- **Website Builder (`scripts/build_website.mjs` & `scripts/release_lib.mjs`):** Copies canonical variable fonts (`PlusJakartaSans`, `JetBrainsMono`) from `assets/fonts/`, copies genuine Retina (`2x`) app captures from `test/**/goldens/`, queries GitHub Releases to generate `website/dist/data/release-manifest.json`, and verifies every local asset reference before deployment.
- **Workflows (`.github/workflows/`):**
  - [`deploy-website.yml`](../.github/workflows/deploy-website.yml) — Deploys `website/dist/` to GitHub Pages whenever website files, fonts, or golden captures change on `main`, or whenever a GitHub Release is published/edited/deleted.
  - [`release-android.yml`](../.github/workflows/release-android.yml) — Runs on `v*` version tags (and safe `workflow_dispatch` dry-run checks) to gate on formatting, static analysis, and all automated tests before building a production-signed APK, generating its `.sha256` digest, publishing the GitHub Release, and refreshing GitHub Pages.

---

## 2. GitHub Repository & GitHub Pages Configuration

1. **Repository Visibility:** `owdvertsbot/Afterglow` is **Public**, allowing unauthenticated HTTPS downloads of GitHub Release `.apk` and `.sha256` assets as well as public GitHub Pages hosting. *(If the repository were ever made private, GitHub Release asset URLs would require authentication and public APK downloads would stop working.)*
2. **GitHub Pages Settings (`Settings → Pages`):**
   - **Build and deployment → Source:** **GitHub Actions** (`build_type: workflow` — already enabled on this repository).
   - **Enforce HTTPS:** Enabled (`https://owdvertsbot.github.io/Afterglow/`).
3. **Actions Workflow Permissions (`Settings → Actions → General`):**
   - Ensure workflows are enabled (`Allow all actions and reusable workflows`). Each workflow declares explicit least-privilege YAML `permissions` (`contents: write` only on the tag release job; `pages: write` and `id-token: write` only on Pages deployment jobs).

---

## 3. Android Production Signing Identity (Active & Provisioned)

**Permanent Public Signing Certificate Metadata (Safe to Verify Publicly):**
- **Application ID:** `app.afterglow.afterglow`
- **Key Alias:** `afterglow_production_release`
- **Certificate Subject (`DN`):** `CN=Afterglow Android Release, OU=Engineering, O=Afterglow, L=London, C=GB`
- **Algorithm & Validity:** `4096-bit RSA` (`SHA256withRSA`, PKCS12), valid `2026-11-30` → `2054-04-17` (`10,000` days)
- **Certificate SHA-256 Fingerprint:** `71:9A:8D:CD:65:08:18:FC:1D:B7:1D:F6:49:15:95:7C:0F:71:00:2B:22:9C:5C:40:86:ED:B3:52:4B:8D:BB:08`
- **Certificate SHA-1 Fingerprint:** `E3:86:C0:5B:3E:AA:1A:84:9D:0F:5F:A1:E5:C2:7C:91:78:F0:C9:C9`

**Critical Security Rules:**
- **Never** commit `.jks` / `.keystore` files, `android/key.properties`, or passwords to Git (`.gitignore` blocks them).
- **Never** lose or rotate your production keystore lightly: Android requires updates installed over an existing APK (`app.afterglow.afterglow`) to share the **exact same signing certificate** (`71:9A:8D:CD:...`). Keep your private Google Drive Signing Vault backup (`Afterglow Production Signing Vault (KEEP PRIVATE)`) and **separately stored** offline password-manager entry safe (never store actual passwords inside the same folder as the keystore).
- Both [`android/app/build.gradle.kts`](../android/app/build.gradle.kts) (`verifyReleaseProductionSigning` task + zero debug fallback on `buildTypes.release`) and [`release-android.yml`](../.github/workflows/release-android.yml) (`apksigner` certificate SHA-256 fingerprint check) **unconditionally refuse** to build or publish debug-signed, unsigned, or mismatched-key release APKs.

### Step 3.1 — Generate Your Production Keystore Once (On Your Local Machine)

```bash
keytool -genkeypair -v \
  -keystore ~/afterglow-production-release.jks \
  -storetype PKCS12 \
  -keyalg RSA \
  -keysize 4096 \
  -validity 10000 \
  -alias afterglow_release
```

### Step 3.2 — Base64-Encode the Keystore & Add GitHub Actions Secrets

Encode the keystore without line wraps:

```bash
# Linux (GNU coreutils)
base64 -w0 ~/afterglow-production-release.jks > /tmp/keystore.b64

# macOS
base64 -i ~/afterglow-production-release.jks | tr -d '\n' > /tmp/keystore.b64
```

In GitHub, open **`Settings → Secrets and variables → Actions → New repository secret`** and add these **four** repository secrets:

| Secret Name | Value |
| :--- | :--- |
| `ANDROID_KEYSTORE_BASE64` | Contents of `/tmp/keystore.b64` |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password chosen in `keytool` |
| `ANDROID_KEY_ALIAS` | Key alias (`afterglow_release`) |
| `ANDROID_KEY_PASSWORD` | Key password chosen in `keytool` |

Delete `/tmp/keystore.b64` from disk immediately after saving the secret (`rm -f /tmp/keystore.b64`).

### Step 3.3 — Local Release Signing (`android/key.properties`)

Every `release` build (`flutter build apk --release` / `assembleRelease` / `bundleRelease`) requires valid production signing credentials (for local performance profiling without production keys, use `flutter run --profile` or `flutter build apk --profile`). To build a signed production release locally, create `android/key.properties` (already gitignored):

```properties
storeFile=/absolute/path/to/afterglow-production-release.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=afterglow_production_release
keyPassword=YOUR_KEY_PASSWORD
```

---

## 4. Release Policy & Semantic Versioning

Everyday commits to `main` (small bug fixes, internal refactors, test additions, or documentation updates) **do not** trigger public APK releases. Public releases are created **only** when you explicitly push a Semantic Versioning tag:

| Version Format | Meaning & When to Publish | Website Behaviour |
| :--- | :--- | :--- |
| **`v0.2.1`** | Signed early-development milestone release (`0.x.y`). | Published as an official signed **Early Development Release** download on the website. |
| **`v1.0.0`** | First complete, production-ready stable Android MVP release. | Becomes the **Latest Stable Release** download on the website. |
| **`v1.0.1`** | Patch release: important bug-fix or quality-hardening batch with no breaking changes. | Replaces `v1.0.0` as the **Latest Stable Release** download. |
| **`v1.1.0`** | Minor feature release: completed milestone or substantial user-facing capability. | Replaces earlier `v1.0.x` builds as the **Latest Stable Release**. |
| **`v2.0.0`** | Major release: major architectural evolution or breaking data/platform requirement change. | Replaces `v1.x` builds as the **Latest Stable Release**. |
| **`v1.1.0-rc.1`** | Pre-release / release candidate (`-alpha`, `-beta`, `-rc`). | Published on GitHub Releases with `--prerelease`; **ignored** by the website's primary download button. |

**Automatic Monotonic Android `versionCode`:**
`release-android.yml` computes `--build-name` and `--build-number` directly from the Git tag (`MAJOR * 100000 + MINOR * 1000 + PATCH * 10`: e.g. `v0.2.1 → 2010`, `v1.0.0 → 100000`, `v1.0.1 → 100010`, `v1.1.0 → 101000`), guaranteeing Android always permits clean in-place upgrades without requiring manual edits to `pubspec.yaml` before tagging.

---

## 5. How to Publish a New Version

Once your changes are merged to `main`, verified green, and the four signing secrets in §3.2 are configured:

```bash
git checkout main
git pull origin main
git tag v1.0.0
git push origin v1.0.0
```

What happens automatically on GitHub Actions (`Release Android APK`):
1. **`verify` job:** Runs `dart format --output=none --set-exit-if-changed .`, `flutter analyze --fatal-infos --fatal-warnings`, `flutter test`, and `node --test scripts/release_pipeline.test.mjs`. If any check fails, the pipeline halts immediately.
2. **`publish-release` job:** Decodes the signing keystore in ephemeral runner memory, builds `afterglow-v1.0.0-android.apk`, verifies with `apksigner` that the certificate is **not** `CN=Android Debug` and matches `71:9A:8D:CD:...`, computes `afterglow-v1.0.0-android.apk.sha256`, generates Markdown release notes from commit history since the previous release tag, publishes the GitHub Release, and deletes the temporary keystore file.
3. **`update-website` job:** Dispatches [`deploy-website.yml`](../.github/workflows/deploy-website.yml) on the authorized `main` branch and awaits its completion, keeping the `github-pages` environment strictly restricted to `main` while deploying the updated `release-manifest.json` + static bundle to `https://owdvertsbot.github.io/Afterglow/`.

---

## 6. How the Website Keeps the Download Link Up to Date

Version numbers, sizes, dates, checksums, and APK URLs are **never** hardcoded in HTML:
1. **Static Build Manifest (`data/release-manifest.json`):** Generated by `scripts/build_website.mjs` whenever `update-website` or `deploy-website.yml` runs, filtering strictly to published, non-draft, non-prerelease `vX.Y.Z` releases whose `.apk` filename does not contain `debug` or `unsigned`.
2. **Progressive Client Refresh (`website/src/app.js`):** Hydrates from `./data/release-manifest.json` immediately on load and performs a lightweight background check against `https://api.github.com/repos/owdvertsbot/Afterglow/releases` so a newly published release is reflected immediately even while the Pages deployment job finishes.
3. **No-Release Honest Fallback:** Until the first signed release is published, `hasStableRelease` is `false` and the website displays a clear pre-release notice rather than offering any debug APK.

---

## 7. Troubleshooting & Maintenance

- **Dry-Run Testing Without Publishing a Release:**
  Trigger **Actions → Release Android APK → Run workflow** (`workflow_dispatch`, e.g. `version_preview = v0.2.1`). This runs the full test suite, verifies the unconditional Gradle `verifyReleaseProductionSigning` guard, verifies keystore & certificate SHA-256 fingerprint access without exposing secrets, and previews generated release notes in the Actions Summary without creating a tag or release.
- **Release Failed at `Verify Android production signing secrets`:**
  One or more of `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, or `ANDROID_KEY_PASSWORD` is missing in `Settings → Secrets and variables → Actions`. Add the missing secret(s) and re-run the failed workflow job.
- **Release Failed at `Format, Analyze & Test Gate`:**
  Fix the formatting/lint/test failure on `main`, delete the un-released tag (`git push --delete origin vX.Y.Z && git tag -d vX.Y.Z`), and re-tag the fixed commit.
- **Maintaining Website Content & Screenshots:**
  - Edit `website/src/index.html`, `website/src/styles.css`, or `website/src/app.js` — **only advertise capabilities that genuinely exist in the shipped app**.
  - Screenshots are copied automatically from `test/design_system/goldens/` and `test/features/goldens/` by `node scripts/build_website.mjs`. Validate locally anytime with:
    ```bash
    node --test scripts/release_pipeline.test.mjs
    node scripts/build_website.mjs
    ```
