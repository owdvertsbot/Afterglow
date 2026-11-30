// Pure Node.js release & version manifest utilities for Afterglow.
// Zero third-party npm dependencies; runs on Node >= 20.

const EXACT_SEMVER_TAG_RE = /^v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)$/;
const FULL_SEMVER_TAG_RE =
  /^v(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-([0-9A-Za-z.-]+))?$/;
const SHA256_HEX_RE = /\b([a-fA-F0-9]{64})\b/;

export const ANDROID_MIN_VERSION_LABEL = 'Android 8.0+ (API 26)';
export const ANDROID_PACKAGE_ID = 'app.afterglow.afterglow';

/**
 * Parses a Git version tag (e.g. "v1.0.0" or "v1.0.0-rc.1") into structured
 * Semantic Versioning fields and a monotonic Android versionCode.
 */
export function parseReleaseTag(rawTag) {
  if (typeof rawTag !== 'string') {
    throw new Error('Release tag must be a string (expected format: vX.Y.Z).');
  }
  const trimmed = rawTag.trim();
  const match = FULL_SEMVER_TAG_RE.exec(trimmed);
  if (!match) {
    throw new Error(
      `Invalid SemVer tag "${rawTag}". Expected format like "v1.0.0" or "v1.1.0-rc.1".`,
    );
  }

  const major = Number.parseInt(match[1], 10);
  const minor = Number.parseInt(match[2], 10);
  const patch = Number.parseInt(match[3], 10);
  const prerelease = match[4] ?? null;

  if (major > 20000 || minor > 99 || patch > 99) {
    throw new Error(
      `SemVer components out of supported versionCode range in "${rawTag}" (minor/patch must be <= 99).`,
    );
  }

  const versionName = prerelease
    ? `${major}.${minor}.${patch}-${prerelease}`
    : `${major}.${minor}.${patch}`;
  const buildNumber = computeAndroidBuildNumber({ major, minor, patch });
  const isNonZeroVersion = major > 0 || minor > 0 || patch > 0;
  const isOfficialRelease = prerelease === null && isNonZeroVersion;
  const isEarlyDevelopment = major === 0;

  return {
    tag: trimmed,
    major,
    minor,
    patch,
    prerelease,
    versionName,
    buildNumber,
    isStable: isOfficialRelease,
    isEarlyDevelopment,
  };
}

/**
 * Computes a strictly monotonic Android versionCode from X.Y.Z:
 *   v1.0.0 -> 100000
 *   v1.0.1 -> 100010
 *   v1.1.0 -> 101000
 *   v2.0.0 -> 200000
 */
export function computeAndroidBuildNumber({ major, minor, patch }) {
  return major * 100000 + minor * 1000 + patch * 10;
}

export function compareSemVerDesc(a, b) {
  if (a.major !== b.major) return b.major - a.major;
  if (a.minor !== b.minor) return b.minor - a.minor;
  if (a.patch !== b.patch) return b.patch - a.patch;
  return String(b.publishedAt ?? '').localeCompare(String(a.publishedAt ?? ''));
}

export function formatBytesHuman(bytes) {
  if (typeof bytes !== 'number' || !Number.isFinite(bytes) || bytes <= 0) {
    return null;
  }
  const mb = bytes / (1024 * 1024);
  if (mb >= 1) {
    return `${mb.toFixed(1)} MB`;
  }
  const kb = bytes / 1024;
  return `${Math.max(1, Math.round(kb))} KB`;
}

export function formatDateHuman(isoString) {
  if (!isoString) return null;
  const parsed = new Date(isoString);
  if (Number.isNaN(parsed.getTime())) return null;
  return new Intl.DateTimeFormat('en-GB', {
    day: 'numeric',
    month: 'short',
    year: 'numeric',
    timeZone: 'UTC',
  }).format(parsed);
}

/**
 * Extracts a 64-char SHA-256 hex digest from either a `.sha256` checksum file
 * or release body markdown.
 */
export function extractSha256(text, apkName = '') {
  if (typeof text !== 'string' || text.trim().length === 0) {
    return null;
  }
  const lines = text.split(/\r?\n/);
  if (apkName) {
    for (const line of lines) {
      if (line.includes(apkName)) {
        const match = SHA256_HEX_RE.exec(line);
        if (match) return match[1].toLowerCase();
      }
    }
  }
  const fallback = SHA256_HEX_RE.exec(text);
  return fallback ? fallback[1].toLowerCase() : null;
}

function isSafeProductionApkAsset(asset) {
  if (!asset || typeof asset.name !== 'string') return false;
  const lower = asset.name.toLowerCase();
  if (!lower.endsWith('.apk')) return false;
  // Never distribute debug or unsigned APKs as official stable downloads.
  if (lower.includes('debug') || lower.includes('unsigned')) return false;
  return Boolean(asset.browser_download_url);
}

/**
 * Selects the highest published, non-draft, non-prerelease stable release
 * (`vX.Y.Z` with `X >= 1`) that carries a signed production `.apk` asset.
 */
export function selectLatestStableRelease(releases, sha256ByTag = {}) {
  if (!Array.isArray(releases) || releases.length === 0) {
    return null;
  }

  const candidates = [];
  for (const rel of releases) {
    if (!rel || rel.draft === true || rel.prerelease === true) {
      continue;
    }
    const rawTag = String(rel.tag_name ?? '').trim();
    if (!EXACT_SEMVER_TAG_RE.test(rawTag)) {
      continue;
    }
    const parsed = parseReleaseTag(rawTag);
    if (!parsed.isStable) {
      continue;
    }

    const assets = Array.isArray(rel.assets) ? rel.assets : [];
    const apkAsset = assets.find(isSafeProductionApkAsset);
    if (!apkAsset) {
      continue;
    }

    const shaAsset = assets.find(
      (a) =>
        typeof a?.name === 'string' &&
        (a.name === `${apkAsset.name}.sha256` ||
          a.name.toLowerCase().endsWith('.sha256')),
    );

    const externalShaText = sha256ByTag[rawTag] ?? '';
    const sha256 =
      extractSha256(externalShaText, apkAsset.name) ??
      extractSha256(String(rel.body ?? ''), apkAsset.name);

    const publishedAt = rel.published_at ?? rel.created_at ?? null;

    candidates.push({
      major: parsed.major,
      minor: parsed.minor,
      patch: parsed.patch,
      tag: parsed.tag,
      version: parsed.versionName,
      buildNumber: parsed.buildNumber,
      isEarlyDevelopment: parsed.isEarlyDevelopment,
      name: String(rel.name || `Afterglow ${parsed.tag}`).trim(),
      publishedAt,
      publishedDateHuman: formatDateHuman(publishedAt),
      apkName: apkAsset.name,
      apkUrl: apkAsset.browser_download_url,
      apkSizeBytes:
        typeof apkAsset.size === 'number' ? apkAsset.size : null,
      apkSizeHuman: formatBytesHuman(apkAsset.size),
      sha256,
      sha256Url: shaAsset?.browser_download_url ?? null,
      releaseUrl:
        rel.html_url ??
        null,
      releaseNotes: cleanReleaseNotes(String(rel.body ?? '')),
    });
  }

  if (candidates.length === 0) {
    return null;
  }

  candidates.sort(compareSemVerDesc);
  const winner = { ...candidates[0] };
  delete winner.major;
  delete winner.minor;
  delete winner.patch;
  return winner;
}

export function cleanReleaseNotes(markdown) {
  if (!markdown || !markdown.trim()) {
    return [];
  }
  const bullets = [];
  for (const rawLine of markdown.split(/\r?\n/)) {
    const line = rawLine.trim();
    if (!line) continue;
    if (line.startsWith('## ')) continue;
    if (line.startsWith('### ')) continue;
    if (line.startsWith('|')) continue;
    if (line.startsWith('```')) break;
    if (/^[-*]\s+/.test(line)) {
      const cleaned = line
        .replace(/^[-*]\s+/, '')
        .replace(/`([^`]+)`/g, '$1')
        .replace(/\*\*([^*]+)\*\*/g, '$1')
        .trim();
      if (cleaned.length > 0 && bullets.length < 6) {
        bullets.push(cleaned);
      }
    }
  }
  return bullets;
}

export function buildReleaseManifest({
  repoOwner = 'owdvertsbot',
  repoName = 'Afterglow',
  releases = [],
  sha256ByTag = {},
  nowIso = new Date().toISOString(),
}) {
  const repositoryUrl = `https://github.com/${repoOwner}/${repoName}`;
  const releasesHistoryUrl = `${repositoryUrl}/releases`;
  const latestRelease = selectLatestStableRelease(releases, sha256ByTag);

  return {
    schemaVersion: 1,
    generatedAt: nowIso,
    repository: `${repoOwner}/${repoName}`,
    repositoryUrl,
    releasesHistoryUrl,
    packageId: ANDROID_PACKAGE_ID,
    minAndroidVersion: ANDROID_MIN_VERSION_LABEL,
    hasStableRelease: latestRelease !== null,
    statusMessage:
      latestRelease !== null
        ? `Afterglow ${latestRelease.tag} is available for Android.`
        : 'Afterglow is currently in active pre-1.0 MVP development. No public stable APK has been published yet — debug builds are never distributed as official downloads.',
    latestRelease,
  };
}
