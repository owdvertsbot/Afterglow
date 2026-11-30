import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { buildWebsite } from './build_website.mjs';
import {
  ANDROID_MIN_VERSION_LABEL,
  ANDROID_PACKAGE_ID,
  buildReleaseManifest,
  computeAndroidBuildNumber,
  extractSha256,
  parseReleaseTag,
  selectLatestStableRelease,
} from './release_lib.mjs';

test('parseReleaseTag validates SemVer tags (including v0.2.1 early dev) and computes strictly increasing Android buildNumbers', () => {
  const v021 = parseReleaseTag('v0.2.1');
  const v100 = parseReleaseTag('v1.0.0');
  const v101 = parseReleaseTag('v1.0.1');
  const v110 = parseReleaseTag('v1.1.0');
  const v200 = parseReleaseTag('v2.0.0');
  const rc = parseReleaseTag('v1.0.0-rc.1');

  assert.equal(v021.versionName, '0.2.1');
  assert.equal(v021.buildNumber, 2010);
  assert.equal(v021.isStable, true);
  assert.equal(v021.isEarlyDevelopment, true);

  assert.equal(v100.versionName, '1.0.0');
  assert.equal(v100.isStable, true);
  assert.equal(v100.isEarlyDevelopment, false);
  assert.equal(rc.isStable, false);

  assert.ok(v021.buildNumber < v100.buildNumber);
  assert.ok(v100.buildNumber < v101.buildNumber);
  assert.ok(v101.buildNumber < v110.buildNumber);
  assert.ok(v110.buildNumber < v200.buildNumber);
  assert.equal(computeAndroidBuildNumber({ major: 1, minor: 2, patch: 3 }), 102030);

  assert.throws(() => parseReleaseTag('1.0.0'), /Invalid SemVer tag/);
  assert.throws(() => parseReleaseTag('v1.0'), /Invalid SemVer tag/);
});

test('selectLatestStableRelease rejects drafts, pre-releases, pre-1.0 tags, and debug APKs', () => {
  const releases = [
    {
      tag_name: 'v0.1.0-m1',
      draft: true,
      prerelease: false,
      assets: [
        {
          name: 'afterglow-v0.1.0-m1-android.apk',
          size: 20_000_000,
          browser_download_url: 'https://github.com/owdvertsbot/Afterglow/releases/download/v0.1.0-m1/app.apk',
        },
      ],
    },
    {
      tag_name: 'v1.2.0-rc.1',
      draft: false,
      prerelease: true,
      assets: [
        {
          name: 'afterglow-v1.2.0-rc.1-android.apk',
          size: 26_000_000,
          browser_download_url: 'https://github.com/owdvertsbot/Afterglow/releases/download/v1.2.0-rc.1/app.apk',
        },
      ],
    },
    {
      tag_name: 'v1.0.0',
      draft: false,
      prerelease: false,
      assets: [
        {
          name: 'app-debug.apk',
          size: 40_000_000,
          browser_download_url: 'https://github.com/owdvertsbot/Afterglow/releases/download/v1.0.0/app-debug.apk',
        },
      ],
    },
  ];

  assert.equal(selectLatestStableRelease(releases), null);
  const manifest = buildReleaseManifest({ releases });
  assert.equal(manifest.hasStableRelease, false);
  assert.equal(manifest.latestRelease, null);
});

test('selectLatestStableRelease picks highest SemVer stable release and extracts APK URL, size, notes, and SHA-256', () => {
  const olderSha =
    '1111111111111111111111111111111111111111111111111111111111111111';
  const sampleSha =
    'a3f5c8e90123456789abcdef0123456789abcdef0123456789abcdef01234567';
  const releases = [
    {
      tag_name: 'v1.0.0',
      name: 'Afterglow v1.0.0',
      draft: false,
      prerelease: false,
      published_at: '2026-12-01T12:00:00Z',
      html_url: 'https://github.com/owdvertsbot/Afterglow/releases/tag/v1.0.0',
      body: `## Afterglow v1.0.0\n- Initial stable release.\n\nSHA-256: \`${olderSha}\`\n`,
      assets: [
        {
          name: 'afterglow-v1.0.0-android.apk',
          size: 24_117_248,
          state: 'uploaded',
          digest: `sha256:${olderSha}`,
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v1.0.0/afterglow-v1.0.0-android.apk',
        },
        {
          name: 'afterglow-v1.0.0-android.apk.sha256',
          size: 96,
          state: 'uploaded',
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v1.0.0/afterglow-v1.0.0-android.apk.sha256',
        },
      ],
    },
    {
      tag_name: 'v1.1.0',
      name: 'Afterglow v1.1.0',
      draft: false,
      prerelease: false,
      published_at: '2026-12-15T18:30:00Z',
      html_url: 'https://github.com/owdvertsbot/Afterglow/releases/tag/v1.1.0',
      body: [
        '## Afterglow v1.1.0',
        '- Added episode-level progress tracking and SpoilerGuard.',
        '- Improved Personal Library filtering speed.',
        '',
        `| **SHA-256** | \`${sampleSha}\` |`,
      ].join('\n'),
      assets: [
        {
          name: 'afterglow-v1.1.0-android.apk',
          size: 26_214_400,
          state: 'uploaded',
          digest: `sha256:${sampleSha}`,
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v1.1.0/afterglow-v1.1.0-android.apk',
        },
        {
          name: 'afterglow-v1.1.0-android.apk.sha256',
          size: 98,
          state: 'uploaded',
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v1.1.0/afterglow-v1.1.0-android.apk.sha256',
        },
      ],
    },
  ];

  const latest = selectLatestStableRelease(releases);
  assert.ok(latest);
  assert.equal(latest.tag, 'v1.1.0');
  assert.equal(latest.version, '1.1.0');
  assert.equal(
    latest.apkUrl,
    'https://github.com/owdvertsbot/Afterglow/releases/download/v1.1.0/afterglow-v1.1.0-android.apk',
  );
  assert.equal(latest.apkSizeHuman, '25.0 MB');
  assert.equal(latest.sha256, sampleSha);
  assert.equal(latest.releaseNotes.length, 2);
  assert.equal(
    extractSha256(`${sampleSha}  afterglow-v1.1.0-android.apk\n`, 'afterglow-v1.1.0-android.apk'),
    sampleSha,
  );
});

test('buildWebsite produces valid static bundle in both pre-release and stable-release states', async () => {
  const tempRoot = mkdtempSync(join(tmpdir(), 'afterglow-web-test-'));
  try {
    const outEmpty = join(tempRoot, 'dist-empty');
    const emptyManifest = await buildWebsite({
      outDir: outEmpty,
      offline: true,
      nowIso: '2026-11-29T20:00:00.000Z',
    });

    assert.equal(emptyManifest.hasStableRelease, false);
    assert.equal(emptyManifest.packageId, ANDROID_PACKAGE_ID);
    assert.equal(emptyManifest.minAndroidVersion, ANDROID_MIN_VERSION_LABEL);
    assert.ok(existsSync(join(outEmpty, '.nojekyll')));
    assert.ok(existsSync(join(outEmpty, 'index.html')));
    assert.ok(existsSync(join(outEmpty, 'assets/screens/home-dark.png')));
    assert.ok(existsSync(join(outEmpty, 'assets/fonts/PlusJakartaSans-Variable.ttf')));

    const html = readFileSync(join(outEmpty, 'index.html'), 'utf8');
    const h1Matches = html.match(/<h1\b/g) ?? [];
    assert.equal(h1Matches.length, 1, 'Page must have exactly one <h1>');
    assert.match(html, /not endorsed or certified by TMDB/);

    // Verify simulated stable release JSON input populates manifest accurately
    const fixturePath = join(tempRoot, 'releases.json');
    const sha = 'b4e6d8f00123456789abcdef0123456789abcdef0123456789abcdef01234567';
    writeFileSync(
      fixturePath,
      JSON.stringify([
        {
          tag_name: 'v1.0.0',
          name: 'Afterglow v1.0.0',
          draft: false,
          prerelease: false,
          published_at: '2026-12-20T10:00:00Z',
          html_url: 'https://github.com/owdvertsbot/Afterglow/releases/tag/v1.0.0',
          body: `- First official signed release.\n\nSHA-256: \`${sha}\``,
          assets: [
            {
              name: 'afterglow-v1.0.0-android.apk',
              size: 23_068_672,
              state: 'uploaded',
              digest: `sha256:${sha}`,
              browser_download_url:
                'https://github.com/owdvertsbot/Afterglow/releases/download/v1.0.0/afterglow-v1.0.0-android.apk',
            },
            {
              name: 'afterglow-v1.0.0-android.apk.sha256',
              size: 95,
              state: 'uploaded',
              browser_download_url:
                'https://github.com/owdvertsbot/Afterglow/releases/download/v1.0.0/afterglow-v1.0.0-android.apk.sha256',
            },
          ],
        },
      ]),
      'utf8',
    );

    const outPopulated = join(tempRoot, 'dist-populated');
    const populatedManifest = await buildWebsite({
      outDir: outPopulated,
      releasesJsonPath: fixturePath,
    });
    assert.equal(populatedManifest.hasStableRelease, true);
    assert.equal(populatedManifest.latestRelease.tag, 'v1.0.0');
    assert.equal(populatedManifest.latestRelease.apkSizeHuman, '22.0 MB');
    assert.equal(populatedManifest.latestRelease.sha256, sha);

    // Verify early-development v0.2.1 release fixture resolves accurately with APK URL and SHA-256
    const v021FixturePath = join(tempRoot, 'releases-v021.json');
    const v021Sha = 'c94370ab77713afa273a40607177d517ba81cf1c7bf5b9932c91d718da84e7de';
    writeFileSync(
      v021FixturePath,
      JSON.stringify([
        {
          tag_name: 'v0.1.0-m1',
          draft: true,
          prerelease: false,
          assets: [],
        },
        {
          tag_name: 'v0.2.1',
          name: 'Afterglow v0.2.1',
          draft: false,
          prerelease: false,
          published_at: '2026-11-30T07:50:07Z',
          html_url: 'https://github.com/owdvertsbot/Afterglow/releases/tag/v0.2.1',
          body: [
            '## Afterglow v0.2.1 — Early Development Release',
            '- Local-first SQLite library, watchlist, half-star ratings, and viewing logs.',
            '',
            `| **SHA-256** | \`${v021Sha}\` |`,
          ].join('\n'),
          assets: [
            {
              name: 'afterglow-v0.2.1-android.apk',
              size: 64_203_271,
              state: 'uploaded',
              digest: `sha256:${v021Sha}`,
              browser_download_url:
                'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.1/afterglow-v0.2.1-android.apk',
            },
            {
              name: 'afterglow-v0.2.1-android.apk.sha256',
              size: 95,
              state: 'uploaded',
              browser_download_url:
                'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.1/afterglow-v0.2.1-android.apk.sha256',
            },
          ],
        },
      ]),
      'utf8',
    );

    const outV021 = join(tempRoot, 'dist-v021');
    const v021Manifest = await buildWebsite({
      outDir: outV021,
      releasesJsonPath: v021FixturePath,
    });
    assert.equal(v021Manifest.hasStableRelease, true);
    assert.equal(v021Manifest.latestRelease.tag, 'v0.2.1');
    assert.equal(v021Manifest.latestRelease.version, '0.2.1');
    assert.equal(v021Manifest.latestRelease.buildNumber, 2010);
    assert.equal(v021Manifest.latestRelease.isEarlyDevelopment, true);
    assert.equal(
      v021Manifest.latestRelease.apkUrl,
      'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.1/afterglow-v0.2.1-android.apk',
    );
    assert.equal(v021Manifest.latestRelease.apkSizeHuman, '61.2 MB');
    assert.equal(v021Manifest.latestRelease.sha256, v021Sha);
  } finally {
    rmSync(tempRoot, { recursive: true, force: true });
  }
});

test('selectLatestStableRelease rejects releases with missing, incomplete, or mismatched APK/checksum assets', () => {
  const validSha = 'c94370ab77713afa273a40607177d517ba81cf1c7bf5b9932c91d718da84e7de';
  const wrongSha = 'ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff';

  const brokenReleases = [
    // 1. Missing .sha256 companion asset
    {
      tag_name: 'v0.2.1',
      draft: false,
      prerelease: false,
      body: `SHA-256: \`${validSha}\``,
      assets: [
        {
          name: 'afterglow-v0.2.1-android.apk',
          size: 64_203_271,
          state: 'uploaded',
          digest: `sha256:${validSha}`,
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.1/afterglow-v0.2.1-android.apk',
        },
      ],
    },
    // 2. Zero-byte or un-uploaded APK asset
    {
      tag_name: 'v0.2.2',
      draft: false,
      prerelease: false,
      body: `SHA-256: \`${validSha}\``,
      assets: [
        {
          name: 'afterglow-v0.2.2-android.apk',
          size: 64_203_271,
          state: 'starter',
          digest: `sha256:${validSha}`,
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.2/afterglow-v0.2.2-android.apk',
        },
        {
          name: 'afterglow-v0.2.2-android.apk.sha256',
          size: 95,
          state: 'uploaded',
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.2/afterglow-v0.2.2-android.apk.sha256',
        },
      ],
    },
    // 3. Mismatched APK digest vs body/checksum file SHA-256
    {
      tag_name: 'v0.2.3',
      draft: false,
      prerelease: false,
      body: `SHA-256: \`${wrongSha}\``,
      assets: [
        {
          name: 'afterglow-v0.2.3-android.apk',
          size: 64_203_271,
          state: 'uploaded',
          digest: `sha256:${validSha}`,
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.3/afterglow-v0.2.3-android.apk',
        },
        {
          name: 'afterglow-v0.2.3-android.apk.sha256',
          size: 95,
          state: 'uploaded',
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.3/afterglow-v0.2.3-android.apk.sha256',
        },
      ],
    },
  ];

  assert.equal(selectLatestStableRelease(brokenReleases), null);

  // Also reject when live fetched .sha256 content is empty or malformed
  const validShape = [
    {
      tag_name: 'v0.2.1',
      draft: false,
      prerelease: false,
      assets: [
        {
          name: 'afterglow-v0.2.1-android.apk',
          size: 64_203_271,
          state: 'uploaded',
          digest: `sha256:${validSha}`,
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.1/afterglow-v0.2.1-android.apk',
        },
        {
          name: 'afterglow-v0.2.1-android.apk.sha256',
          size: 95,
          state: 'uploaded',
          browser_download_url:
            'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.1/afterglow-v0.2.1-android.apk.sha256',
        },
      ],
    },
  ];
  assert.equal(selectLatestStableRelease(validShape, { 'v0.2.1': '' }), null);
  assert.equal(selectLatestStableRelease(validShape, { 'v0.2.1': `${wrongSha}  afterglow-v0.2.1-android.apk` }), null);
  assert.equal(
    selectLatestStableRelease(validShape, { 'v0.2.1': `${validSha}  afterglow-v0.2.1-android.apk` })?.sha256,
    validSha,
  );
});

test('android/app/build.gradle.kts and release-android.yml preserve signing & github-pages main-branch invariants', () => {
  const gradleKts = readFileSync(
    new URL('../android/app/build.gradle.kts', import.meta.url),
    'utf8',
  );
  assert.doesNotMatch(
    gradleKts,
    /signingConfigs\.getByName\(\s*"debug"\s*\)/,
    'Release build configuration must never fall back to the debug signingConfig',
  );
  assert.match(gradleKts, /VerifyReleaseProductionSigningTask/);
  assert.match(gradleKts, /CN=Android Debug/);

  const releaseWorkflow = readFileSync(
    new URL('../.github/workflows/release-android.yml', import.meta.url),
    'utf8',
  );
  assert.doesNotMatch(
    releaseWorkflow,
    /environment:\s*\n\s*name:\s*github-pages/,
    'Tag-triggered release workflow must delegate Pages deployment to main-branch deploy-website.yml',
  );
  assert.match(releaseWorkflow, /gh workflow run deploy-website\.yml --repo "\$REPO" --ref main/);
});

test('resolveReleaseUiLabels classifies no-release, early-development (v0.2.1), and stable (v1.0.0) accurately without misleading stable claims', async () => {
  const { resolveReleaseUiLabels } = await import('../website/src/app.js');
  const sha = 'c94370ab77713afa273a40607177d517ba81cf1c7bf5b9932c91d718da84e7de';

  // 1. No published release
  const noneManifest = buildReleaseManifest({ releases: [] });
  const noneLabels = resolveReleaseUiLabels(noneManifest.latestRelease);
  assert.equal(noneLabels.badgeState, 'pre-release');
  assert.equal(noneLabels.badgeText, 'Pre-1.0 Development · No Published Release Yet');
  assert.equal(noneLabels.specVersionLabel, 'Latest Release Version');
  assert.equal(noneLabels.footerVersionText, 'Pre-1.0 MVP');

  // 2. Early-development release (v0.2.1)
  const v021Manifest = buildReleaseManifest({
    releases: [
      {
        tag_name: 'v0.2.1',
        name: 'Afterglow v0.2.1',
        draft: false,
        prerelease: false,
        published_at: '2026-11-30T07:00:00Z',
        assets: [
          {
            name: 'afterglow-v0.2.1-android.apk',
            size: 64_203_271,
            state: 'uploaded',
            digest: `sha256:${sha}`,
            browser_download_url:
              'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.1/afterglow-v0.2.1-android.apk',
          },
          {
            name: 'afterglow-v0.2.1-android.apk.sha256',
            size: 95,
            state: 'uploaded',
            browser_download_url:
              'https://github.com/owdvertsbot/Afterglow/releases/download/v0.2.1/afterglow-v0.2.1-android.apk.sha256',
          },
        ],
      },
    ],
  });
  const v021Labels = resolveReleaseUiLabels(v021Manifest.latestRelease);
  assert.equal(v021Labels.isEarlyDev, true);
  assert.equal(v021Labels.badgeState, 'pre-release');
  assert.equal(v021Labels.badgeText, 'Early Development Release · v0.2.1');
  assert.equal(v021Labels.heroVersionPill, 'Early Release v0.2.1');
  assert.equal(v021Labels.specVersionLabel, 'Latest Early Release');
  assert.equal(v021Labels.versionValueText, '0.2.1 (Early Dev)');
  assert.equal(v021Labels.footerVersionText, 'Latest Early Release v0.2.1');
  assert.doesNotMatch(v021Labels.footerVersionText, /Stable/i);
  assert.doesNotMatch(v021Labels.specVersionLabel, /Stable/i);

  // 3. Stable release (v1.0.0)
  const v100Manifest = buildReleaseManifest({
    releases: [
      {
        tag_name: 'v1.0.0',
        name: 'Afterglow v1.0.0',
        draft: false,
        prerelease: false,
        published_at: '2026-12-15T12:00:00Z',
        assets: [
          {
            name: 'afterglow-v1.0.0-android.apk',
            size: 25_165_824,
            state: 'uploaded',
            digest: `sha256:${sha}`,
            browser_download_url:
              'https://github.com/owdvertsbot/Afterglow/releases/download/v1.0.0/afterglow-v1.0.0-android.apk',
          },
          {
            name: 'afterglow-v1.0.0-android.apk.sha256',
            size: 95,
            state: 'uploaded',
            browser_download_url:
              'https://github.com/owdvertsbot/Afterglow/releases/download/v1.0.0/afterglow-v1.0.0-android.apk.sha256',
          },
        ],
      },
    ],
  });
  const v100Labels = resolveReleaseUiLabels(v100Manifest.latestRelease);
  assert.equal(v100Labels.isEarlyDev, false);
  assert.equal(v100Labels.badgeState, 'stable');
  assert.equal(v100Labels.badgeText, 'Latest Stable Release · v1.0.0');
  assert.equal(v100Labels.heroVersionPill, 'Latest Stable v1.0.0');
  assert.equal(v100Labels.specVersionLabel, 'Latest Stable Version');
  assert.equal(v100Labels.versionValueText, '1.0.0');
  assert.equal(v100Labels.footerVersionText, 'Latest Stable v1.0.0');
});
