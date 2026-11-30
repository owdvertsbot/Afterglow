// Progressive UI & release-manifest hydration for the official Afterglow website.
// Uses ./data/release-manifest.json built by GitHub Actions as the primary static
// source of truth, with an optional live check against the public GitHub Releases
// API so newly published stable tags appear immediately even while Pages deploys.

const EXACT_STABLE_TAG_RE = /^v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/;
const SHA256_RE = /\b([a-fA-F0-9]{64})\b/;
const STORAGE_THEME_KEY = 'afterglow_site_theme';

function initTheme() {
  const root = document.documentElement;
  const toggleBtn = document.getElementById('theme-toggle-btn');
  const toggleLabel = document.getElementById('theme-toggle-label');
  const metaTheme = document.getElementById('meta-theme-color');

  const saved = safeReadStorage(STORAGE_THEME_KEY);
  const initialTheme = saved === 'light' || saved === 'dark' ? saved : 'dark';
  applyTheme(initialTheme);

  toggleBtn?.addEventListener('click', () => {
    const current = root.getAttribute('data-theme') === 'light' ? 'light' : 'dark';
    const next = current === 'dark' ? 'light' : 'dark';
    applyTheme(next);
    safeWriteStorage(STORAGE_THEME_KEY, next);
  });

  function applyTheme(theme) {
    root.setAttribute('data-theme', theme);
    if (toggleLabel) {
      toggleLabel.textContent = theme === 'dark' ? 'Daylight Iris' : 'Night Premiere';
    }
    if (metaTheme) {
      metaTheme.setAttribute('content', theme === 'dark' ? '#0a0a0e' : '#f6f6fa');
    }
    syncThemeAwareScreenshots(theme);
  }
}

function safeReadStorage(key) {
  try {
    return window.localStorage.getItem(key);
  } catch {
    return null;
  }
}

function safeWriteStorage(key, value) {
  try {
    window.localStorage.setItem(key, value);
  } catch {
    // Ignore private-mode storage restrictions.
  }
}

function syncThemeAwareScreenshots(theme) {
  const heroImg = document.getElementById('hero-primary-screen');
  if (heroImg) {
    const nextHeroSrc =
      theme === 'light'
        ? heroImg.getAttribute('data-light-src')
        : heroImg.getAttribute('data-dark-src');
    if (nextHeroSrc) {
      heroImg.setAttribute('src', nextHeroSrc);
    }
  }

  const selectedTab = document.querySelector('.screen-tab-btn[aria-selected="true"]');
  const stageImg = document.getElementById('showcase-active-img');
  if (selectedTab && stageImg) {
    const nextStageSrc =
      theme === 'light'
        ? selectedTab.getAttribute('data-light-src')
        : selectedTab.getAttribute('data-dark-src');
    if (nextStageSrc) {
      stageImg.setAttribute('src', nextStageSrc);
    }
  }
}

function initScreenshotShowcase() {
  const tabs = Array.from(document.querySelectorAll('.screen-tab-btn'));
  const panel = document.getElementById('screen-preview-panel');
  const stageImg = document.getElementById('showcase-active-img');
  const stageCaption = document.getElementById('showcase-active-caption');

  if (tabs.length === 0 || !stageImg) return;

  function activateTab(targetTab, moveFocus = false) {
    const theme =
      document.documentElement.getAttribute('data-theme') === 'light'
        ? 'light'
        : 'dark';
    for (const tab of tabs) {
      const isSelected = tab === targetTab;
      tab.setAttribute('aria-selected', isSelected ? 'true' : 'false');
      tab.setAttribute('tabindex', isSelected ? '0' : '-1');
    }
    if (panel && targetTab.id) {
      panel.setAttribute('aria-labelledby', targetTab.id);
    }
    const nextSrc =
      theme === 'light'
        ? targetTab.getAttribute('data-light-src')
        : targetTab.getAttribute('data-dark-src');
    if (nextSrc) {
      stageImg.setAttribute('src', nextSrc);
    }
    const caption = targetTab.getAttribute('data-caption');
    if (caption && stageCaption) {
      stageCaption.textContent = caption;
    }
    if (moveFocus) {
      targetTab.focus();
    }
  }

  tabs.forEach((tab, idx) => {
    tab.setAttribute('tabindex', idx === 0 ? '0' : '-1');
    tab.addEventListener('click', () => activateTab(tab, false));
    tab.addEventListener('keydown', (event) => {
      if (event.key === 'ArrowDown' || event.key === 'ArrowRight') {
        event.preventDefault();
        const next = tabs[(idx + 1) % tabs.length];
        activateTab(next, true);
      } else if (event.key === 'ArrowUp' || event.key === 'ArrowLeft') {
        event.preventDefault();
        const prev = tabs[(idx - 1 + tabs.length) % tabs.length];
        activateTab(prev, true);
      }
    });
  });
}

function formatBytes(bytes) {
  if (typeof bytes !== 'number' || !Number.isFinite(bytes) || bytes <= 0) {
    return null;
  }
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}

function formatUtcDate(iso) {
  if (!iso) return null;
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return null;
  return new Intl.DateTimeFormat('en-GB', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
    timeZone: 'UTC',
  }).format(date);
}

function extractBullets(body) {
  if (!body) return [];
  const items = [];
  for (const raw of String(body).split(/\r?\n/)) {
    const line = raw.trim();
    if (/^[-*]\s+/.test(line)) {
      const cleaned = line
        .replace(/^[-*]\s+/, '')
        .replace(/`([^`]+)`/g, '$1')
        .replace(/\*\*([^*]+)\*\*/g, '$1')
        .trim();
      if (cleaned && items.length < 6) {
        items.push(cleaned);
      }
    }
  }
  return items;
}

function parseLiveReleasesPayload(releases) {
  if (!Array.isArray(releases)) return null;
  const valid = [];
  for (const rel of releases) {
    if (!rel || rel.draft || rel.prerelease) continue;
    const tag = String(rel.tag_name || '').trim();
    const match = EXACT_STABLE_TAG_RE.exec(tag);
    if (!match) continue;
    const assets = Array.isArray(rel.assets) ? rel.assets : [];
    const apk = assets.find((a) => {
      const name = String(a?.name || '').toLowerCase();
      const url = String(a?.browser_download_url || '');
      return (
        name.endsWith('.apk') &&
        !name.includes('debug') &&
        !name.includes('unsigned') &&
        typeof a?.size === 'number' &&
        a.size > 0 &&
        (a?.state === undefined || a.state === 'uploaded') &&
        url.startsWith('https://github.com/')
      );
    });
    if (!apk) continue;

    const shaAsset = assets.find((a) => {
      const name = String(a?.name || '');
      const url = String(a?.browser_download_url || '');
      return (
        (name === `${apk.name}.sha256` || name.toLowerCase().endsWith('.sha256')) &&
        typeof a?.size === 'number' &&
        a.size > 0 &&
        (a?.state === undefined || a.state === 'uploaded') &&
        url.startsWith('https://github.com/')
      );
    });
    if (!shaAsset) continue;

    const majorNum = Number.parseInt(match[1], 10);
    const minorNum = Number.parseInt(match[2], 10);
    const patchNum = Number.parseInt(match[3], 10);
    if (majorNum === 0 && minorNum === 0 && patchNum === 0) continue;

    const digestMatch = /^sha256:([a-fA-F0-9]{64})$/.exec(String(apk.digest || '').trim());
    const digestSha = digestMatch ? digestMatch[1].toLowerCase() : null;
    const bodyMatch = SHA256_RE.exec(String(rel.body || ''));
    const bodySha = bodyMatch ? bodyMatch[1].toLowerCase() : null;
    if (digestSha && bodySha && digestSha !== bodySha) continue;
    const sha256 = digestSha || bodySha;
    if (!sha256) continue;

    valid.push({
      major: majorNum,
      minor: minorNum,
      patch: patchNum,
      isEarlyDevelopment: majorNum === 0,
      tag,
      version: `${match[1]}.${match[2]}.${match[3]}`,
      publishedAt: rel.published_at || null,
      publishedDateHuman: formatUtcDate(rel.published_at),
      apkName: apk.name,
      apkUrl: apk.browser_download_url,
      apkSizeHuman: formatBytes(apk.size),
      sha256,
      releaseUrl: rel.html_url || null,
      releaseNotes: extractBullets(rel.body),
    });
  }
  if (valid.length === 0) return null;
  valid.sort((a, b) =>
    a.major !== b.major
      ? b.major - a.major
      : a.minor !== b.minor
        ? b.minor - a.minor
        : b.patch - a.patch,
  );
  return valid[0];
}

export function resolveReleaseUiLabels(latest) {
  if (!latest) {
    return {
      badgeState: 'pre-release',
      badgeText: 'Pre-1.0 Development · No Published Release Yet',
      specVersionLabel: 'Latest Release Version',
      footerVersionText: 'Pre-1.0 MVP',
    };
  }

  const isEarlyDev = latest.isEarlyDevelopment === true;
  return {
    isEarlyDev,
    badgeState: isEarlyDev ? 'pre-release' : 'stable',
    badgeText: isEarlyDev
      ? `Early Development Release · ${latest.tag}`
      : `Latest Stable Release · ${latest.tag}`,
    heroVersionPill: isEarlyDev
      ? `Early Release ${latest.tag}`
      : `Latest Stable ${latest.tag}`,
    specVersionLabel: isEarlyDev ? 'Latest Early Release' : 'Latest Stable Version',
    versionValueText: isEarlyDev ? `${latest.version} (Early Dev)` : latest.version,
    footerVersionText: isEarlyDev
      ? `Latest Early Release ${latest.tag}`
      : `Latest Stable ${latest.tag}`,
    descriptionText: isEarlyDev
      ? 'Official production-signed early development APK built via GitHub Actions (Milestones 1–2.1: Ultraviolet Cinema design system, local SQLite library, watchlist, half-star ratings, and flexible viewing history).'
      : 'Official signed production Android APK built from verified source via GitHub Actions. Installs cleanly and preserves your local library across updates.',
  };
}

export function renderManifestState(manifest) {
  if (!manifest) return;

  const minAndroidEl = document.getElementById('release-min-android');
  const prevLinks = [
    document.getElementById('previous-releases-link'),
    document.getElementById('footer-releases-link'),
  ];
  if (minAndroidEl && manifest.minAndroidVersion) {
    minAndroidEl.textContent = manifest.minAndroidVersion;
  }
  for (const el of prevLinks) {
    if (el && manifest.releasesHistoryUrl) {
      el.setAttribute('href', manifest.releasesHistoryUrl);
    }
  }

  const latest = manifest.hasStableRelease ? manifest.latestRelease : null;
  const labels = resolveReleaseUiLabels(latest);

  const badge = document.getElementById('release-status-badge');
  const badgeText = document.getElementById('release-status-text');
  const titleEl = document.getElementById('download-release-title');
  const descEl = document.getElementById('download-status-description');
  const downloadBtn = document.getElementById('apk-download-btn');
  const downloadLabel = document.getElementById('apk-download-btn-label');
  const heroDownloadLabel = document.getElementById('hero-download-label');
  const heroVersionPill = document.getElementById('hero-version-pill');
  const versionLabelEl = document.getElementById('release-version-label');
  const versionEl = document.getElementById('release-version');
  const dateEl = document.getElementById('release-date');
  const sizeEl = document.getElementById('release-size');
  const notesList = document.getElementById('release-notes-list');
  const shaEl = document.getElementById('release-sha256');
  const copyBtn = document.getElementById('copy-sha256-btn');
  const footerVersion = document.getElementById('footer-release-version');

  badge?.setAttribute('data-state', labels.badgeState);
  if (badgeText) badgeText.textContent = labels.badgeText;
  if (versionLabelEl) versionLabelEl.textContent = labels.specVersionLabel;
  if (footerVersion) footerVersion.textContent = labels.footerVersionText;

  if (!latest) {
    if (descEl && manifest.statusMessage) descEl.textContent = manifest.statusMessage;
    if (downloadBtn) {
      downloadBtn.classList.add('btn-disabled');
      downloadBtn.setAttribute('aria-disabled', 'true');
      downloadBtn.removeAttribute('download');
    }
    return;
  }

  if (titleEl) {
    titleEl.textContent = `Afterglow ${latest.version} for Android`;
  }
  if (descEl) {
    descEl.textContent = labels.descriptionText;
  }
  if (downloadBtn && latest.apkUrl) {
    downloadBtn.setAttribute('href', latest.apkUrl);
    downloadBtn.classList.remove('btn-disabled');
    downloadBtn.setAttribute('aria-disabled', 'false');
  }
  if (downloadLabel) {
    downloadLabel.textContent = latest.apkSizeHuman
      ? `Download APK (${latest.tag} · ${latest.apkSizeHuman})`
      : `Download Android APK (${latest.tag})`;
  }
  if (heroDownloadLabel) {
    heroDownloadLabel.textContent = `Download for Android (${latest.tag})`;
  }
  if (heroVersionPill) {
    heroVersionPill.textContent = labels.heroVersionPill;
  }
  if (versionEl) {
    versionEl.textContent = labels.versionValueText;
  }
  if (dateEl) {
    dateEl.textContent = latest.publishedDateHuman || 'Published';
  }
  if (sizeEl) {
    sizeEl.textContent = latest.apkSizeHuman || 'Verified on GitHub';
  }

  if (notesList && Array.isArray(latest.releaseNotes) && latest.releaseNotes.length > 0) {
    notesList.replaceChildren(
      ...latest.releaseNotes.map((item) => {
        const li = document.createElement('li');
        li.textContent = item;
        return li;
      }),
    );
  }

  if (shaEl) {
    shaEl.textContent =
      latest.sha256 || 'See .sha256 checksum file attached to GitHub Release.';
  }
  if (copyBtn && latest.sha256) {
    copyBtn.classList.remove('btn-disabled');
    copyBtn.setAttribute('aria-disabled', 'false');
    copyBtn.disabled = false;
    copyBtn.dataset.sha256 = latest.sha256;
  }
}

function initShaCopyButton() {
  const copyBtn = document.getElementById('copy-sha256-btn');
  const copyLabel = document.getElementById('copy-sha256-label');
  const liveRegion = document.getElementById('copy-feedback-live');

  copyBtn?.addEventListener('click', async () => {
    const hash = copyBtn.dataset.sha256;
    if (!hash) return;
    try {
      await navigator.clipboard.writeText(hash);
      if (copyLabel) copyLabel.textContent = 'Copied SHA-256';
      if (liveRegion) liveRegion.textContent = 'SHA-256 checksum copied to clipboard.';
      window.setTimeout(() => {
        if (copyLabel) copyLabel.textContent = 'Copy SHA-256';
      }, 2400);
    } catch {
      if (liveRegion) liveRegion.textContent = 'Select the SHA-256 text above to copy manually.';
    }
  });
}

async function hydrateReleaseMetadata() {
  let manifest = null;
  try {
    const res = await fetch('./data/release-manifest.json', { cache: 'no-store' });
    if (res.ok) {
      manifest = await res.json();
      renderManifestState(manifest);
    }
  } catch {
    // Keep clean HTML fallback if local fetch is unavailable.
  }

  // Optional live check against GitHub Releases API so a brand-new official release
  // becomes downloadable even while the Pages deployment job is finishing.
  const repoSlug = manifest?.repository || 'owdvertsbot/Afterglow';
  try {
    const apiRes = await fetch(
      `https://api.github.com/repos/${repoSlug}/releases?per_page=15`,
      { headers: { Accept: 'application/vnd.github+json' } },
    );
    if (!apiRes.ok) return;
    const releases = await apiRes.json();
    const liveLatest = parseLiveReleasesPayload(releases);
    if (liveLatest) {
      renderManifestState({
        ...(manifest || {}),
        hasStableRelease: true,
        latestRelease: {
          ...(manifest?.latestRelease || {}),
          ...liveLatest,
          sha256: liveLatest.sha256 || manifest?.latestRelease?.sha256 || null,
        },
      });
    }
  } catch {
    // Graceful no-op when offline or rate-limited; static manifest remains authoritative.
  }
}

if (typeof document !== 'undefined') {
  initTheme();
  initScreenshotShowcase();
  initShaCopyButton();
  hydrateReleaseMetadata();
}
