#!/usr/bin/env node
// Builds the official Afterglow static website into website/dist/ with zero
// third-party npm dependencies, copying canonical app fonts & genuine Retina
// screenshots and generating website/dist/data/release-manifest.json from
// GitHub Releases.

import {
  copyFileSync,
  existsSync,
  mkdirSync,
  readdirSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { buildReleaseManifest } from './release_lib.mjs';

const __dirname = dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = resolve(__dirname, '..');
const SRC_DIR = join(REPO_ROOT, 'website', 'src');
const DEFAULT_OUT_DIR = join(REPO_ROOT, 'website', 'dist');

const GENUINE_SCREENSHOT_MAP = [
  {
    src: 'test/design_system/goldens/01_home_night_premiere_phone.png',
    dest: 'assets/screens/home-dark.png',
  },
  {
    src: 'test/design_system/goldens/02_home_daylight_iris_phone.png',
    dest: 'assets/screens/home-light.png',
  },
  {
    src: 'test/features/goldens/m2_01_watchlist_queue_dark.png',
    dest: 'assets/screens/watchlist-dark.png',
  },
  {
    src: 'test/features/goldens/m2_03_library_collection_dark.png',
    dest: 'assets/screens/library-dark.png',
  },
  {
    src: 'test/features/goldens/m2_07_library_collection_light.png',
    dest: 'assets/screens/library-light.png',
  },
  {
    src: 'test/features/goldens/m2_04_library_viewing_logs_dark.png',
    dest: 'assets/screens/viewing-logs-dark.png',
  },
  {
    src: 'test/features/goldens/m2_05_title_tracking_detail_dark.png',
    dest: 'assets/screens/title-tracking-dark.png',
  },
  {
    src: 'test/features/goldens/m2_06_watch_log_sheet_dark.png',
    dest: 'assets/screens/watch-log-sheet-dark.png',
  },
  {
    src: 'test/design_system/goldens/04_search_dark_phone.png',
    dest: 'assets/screens/search-dark.png',
  },
];

const CANONICAL_FONT_MAP = [
  {
    src: 'assets/fonts/PlusJakartaSans/PlusJakartaSans-Variable.ttf',
    dest: 'assets/fonts/PlusJakartaSans-Variable.ttf',
  },
  {
    src: 'assets/fonts/PlusJakartaSans/OFL.txt',
    dest: 'assets/fonts/PlusJakartaSans-OFL.txt',
  },
  {
    src: 'assets/fonts/JetBrainsMono/JetBrainsMono-Variable.ttf',
    dest: 'assets/fonts/JetBrainsMono-Variable.ttf',
  },
  {
    src: 'assets/fonts/JetBrainsMono/OFL.txt',
    dest: 'assets/fonts/JetBrainsMono-OFL.txt',
  },
];

function parseArgs(argv) {
  const args = {};
  for (let i = 2; i < argv.length; i += 1) {
    const key = argv[i];
    if (key === '--offline') {
      args.offline = true;
      continue;
    }
    if (key === '--strict-remote') {
      args.strictRemote = true;
      continue;
    }
    if (key.startsWith('--')) {
      args[key.slice(2)] = argv[i + 1] ?? '';
      i += 1;
    }
  }
  return args;
}

async function fetchJson(url, token) {
  const headers = {
    Accept: 'application/vnd.github+json',
    'User-Agent': 'afterglow-website-builder/1.0',
  };
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }
  const response = await fetch(url, { headers });
  if (!response.ok) {
    throw new Error(`GitHub API ${response.status} for ${url}`);
  }
  return response.json();
}

async function fetchPublicText(url) {
  const response = await fetch(url, {
    headers: {
      'User-Agent': 'afterglow-website-builder/1.0',
    },
  });
  if (!response.ok) {
    return '';
  }
  return response.text();
}

async function loadReleases({
  repoOwner,
  repoName,
  releasesJsonPath,
  offline,
  strictRemote = false,
}) {
  if (releasesJsonPath) {
    const raw = readFileSync(resolve(releasesJsonPath), 'utf8');
    const parsed = JSON.parse(raw);
    return { releases: Array.isArray(parsed) ? parsed : [parsed], sha256ByTag: {} };
  }
  if (offline) {
    return { releases: [], sha256ByTag: {} };
  }

  const token = process.env.GITHUB_TOKEN || process.env.GH_TOKEN || '';
  const apiUrl = `https://api.github.com/repos/${repoOwner}/${repoName}/releases?per_page=30`;
  try {
    const releases = await fetchJson(apiUrl, token);
    const sha256ByTag = {};
    for (const rel of Array.isArray(releases) ? releases : []) {
      if (!rel || rel.draft === true || rel.prerelease === true) continue;
      const tag = String(rel.tag_name ?? '').trim();
      const assets = Array.isArray(rel.assets) ? rel.assets : [];
      const shaAsset = assets.find(
        (a) =>
          typeof a?.name === 'string' &&
          a.name.toLowerCase().endsWith('.sha256') &&
          typeof a?.browser_download_url === 'string' &&
          a.browser_download_url.startsWith('https://github.com/'),
      );
      if (tag && shaAsset) {
        sha256ByTag[tag] = await fetchPublicText(shaAsset.browser_download_url);
      }
    }
    return { releases, sha256ByTag };
  } catch (err) {
    if (strictRemote) {
      throw err;
    }
    console.warn(
      `[build_website] Warning: could not query live GitHub Releases (${err.message}); falling back to empty release list.`,
    );
    return { releases: [], sha256ByTag: {} };
  }
}

function copyCheckedAsset(srcRel, destAbs) {
  const srcAbs = join(REPO_ROOT, srcRel);
  if (!existsSync(srcAbs)) {
    throw new Error(`Missing canonical repository asset: ${srcRel}`);
  }
  mkdirSync(dirname(destAbs), { recursive: true });
  copyFileSync(srcAbs, destAbs);
}

function verifyLocalReferences(outDir) {
  const indexHtml = readFileSync(join(outDir, 'index.html'), 'utf8');
  const stylesCss = readFileSync(join(outDir, 'styles.css'), 'utf8');

  const attrPattern = /\b(?:href|src)="([^"]+)"/g;
  let match;
  while ((match = attrPattern.exec(indexHtml)) !== null) {
    const target = match[1];
    if (
      target.startsWith('http://') ||
      target.startsWith('https://') ||
      target.startsWith('#') ||
      target.startsWith('mailto:') ||
      target.startsWith('data:')
    ) {
      continue;
    }
    const cleanRel = target.replace(/^\.\//, '').split('?')[0].split('#')[0];
    if (!cleanRel) continue;
    const resolved = join(outDir, cleanRel);
    if (!existsSync(resolved)) {
      throw new Error(
        `Broken local HTML asset reference "${target}" -> not found at ${resolved}`,
      );
    }
  }

  const cssUrlPattern = /url\(['"]?([^'")]+)['"]?\)/g;
  while ((match = cssUrlPattern.exec(stylesCss)) !== null) {
    const target = match[1];
    if (target.startsWith('data:') || target.startsWith('http')) continue;
    const resolved = resolve(outDir, target.split('?')[0].split('#')[0]);
    if (!existsSync(resolved)) {
      throw new Error(
        `Broken CSS url() reference "${target}" -> not found at ${resolved}`,
      );
    }
  }
}

export async function buildWebsite({
  outDir = DEFAULT_OUT_DIR,
  repoOwner = 'owdvertsbot',
  repoName = 'Afterglow',
  releasesJsonPath = '',
  offline = false,
  strictRemote = false,
  nowIso,
} = {}) {
  rmSync(outDir, { recursive: true, force: true });
  mkdirSync(outDir, { recursive: true });

  for (const entry of readdirSync(SRC_DIR, { withFileTypes: true })) {
    if (entry.isFile()) {
      copyFileSync(join(SRC_DIR, entry.name), join(outDir, entry.name));
    }
  }

  for (const item of CANONICAL_FONT_MAP) {
    copyCheckedAsset(item.src, join(outDir, item.dest));
  }

  for (const item of GENUINE_SCREENSHOT_MAP) {
    copyCheckedAsset(item.src, join(outDir, item.dest));
  }

  const { releases, sha256ByTag } = await loadReleases({
    repoOwner,
    repoName,
    releasesJsonPath,
    offline,
    strictRemote,
  });

  const manifest = buildReleaseManifest({
    repoOwner,
    repoName,
    releases,
    sha256ByTag,
    nowIso,
  });

  const dataDir = join(outDir, 'data');
  mkdirSync(dataDir, { recursive: true });
  writeFileSync(
    join(dataDir, 'release-manifest.json'),
    `${JSON.stringify(manifest, null, 2)}\n`,
    'utf8',
  );

  // Bypass Jekyll processing on GitHub Pages so all static files serve verbatim.
  writeFileSync(join(outDir, '.nojekyll'), '', 'utf8');

  verifyLocalReferences(outDir);
  return manifest;
}

if (resolve(process.argv[1] ?? '') === fileURLToPath(import.meta.url)) {
  const args = parseArgs(process.argv);
  const repositoryEnv = process.env.GITHUB_REPOSITORY || 'owdvertsbot/Afterglow';
  const [owner, name] = repositoryEnv.split('/');
  const outDir = args.out ? resolve(args.out) : DEFAULT_OUT_DIR;

  const manifest = await buildWebsite({
    outDir,
    repoOwner: args.owner || owner || 'owdvertsbot',
    repoName: args.repo || name || 'Afterglow',
    releasesJsonPath: args['releases-json'] || '',
    offline: Boolean(args.offline),
    strictRemote: Boolean(args.strictRemote),
  });

  console.log(
    `[build_website] Built website into ${outDir} (hasStableRelease=${manifest.hasStableRelease}${
      manifest.latestRelease ? `, latest=${manifest.latestRelease.tag}` : ''
    })`,
  );
}
