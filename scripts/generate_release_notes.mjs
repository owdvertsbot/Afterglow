#!/usr/bin/env node
// Generates structured Markdown release notes for a tagged Afterglow release.

import { execFileSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import {
  ANDROID_MIN_VERSION_LABEL,
  ANDROID_PACKAGE_ID,
  formatBytesHuman,
  parseReleaseTag,
} from './release_lib.mjs';

function parseArgs(argv) {
  const args = {};
  for (let i = 2; i < argv.length; i += 1) {
    const key = argv[i];
    if (key.startsWith('--')) {
      args[key.slice(2)] = argv[i + 1] ?? '';
      i += 1;
    }
  }
  return args;
}

function findPreviousStableTag(currentTag) {
  try {
    const output = execFileSync(
      'git',
      ['tag', '--list', 'v[0-9]*.[0-9]*.[0-9]*', '--sort=-v:refname'],
      { encoding: 'utf8' },
    );
    const tags = output
      .split(/\r?\n/)
      .map((t) => t.trim())
      .filter(Boolean);
    for (const candidate of tags) {
      if (candidate === currentTag) continue;
      if (candidate.includes('-')) continue;
      return candidate;
    }
  } catch {
    // Ignore if git history has no previous version tags.
  }
  return null;
}

function collectCommitHighlights(previousTag, currentRef = 'HEAD') {
  try {
    const range = previousTag ? `${previousTag}..${currentRef}` : currentRef;
    const args = previousTag
      ? ['log', range, '--no-merges', '--pretty=format:%s (%h)']
      : ['log', '-n', '15', '--no-merges', '--pretty=format:%s (%h)'];
    const output = execFileSync('git', args, { encoding: 'utf8' });
    return output
      .split(/\r?\n/)
      .map((line) => line.trim())
      .filter(Boolean)
      .slice(0, 15);
  } catch {
    return [];
  }
}

const args = parseArgs(process.argv);
const parsed = parseReleaseTag(args.tag || 'v1.0.0');
const apkName = args.apk || `afterglow-${parsed.tag}-android.apk`;
const apkSizeBytes = Number.parseInt(args['apk-size'] || '0', 10);
const apkSizeLabel = formatBytesHuman(apkSizeBytes) || 'Verified on GitHub Release';
const sha256 = (args.sha256 || '').trim().toLowerCase();
const previousTag = findPreviousStableTag(parsed.tag);
const commits = collectCommitHighlights(previousTag);

const lines = [
  `## Afterglow ${parsed.tag}${parsed.isEarlyDevelopment ? ' — Early Development Release' : ''}`,
  '',
  ...(parsed.isEarlyDevelopment
    ? [
        '> **Early Development Preview (Pre-1.0 MVP):** Includes the completed *Ultraviolet Cinema* design system and local-first SQLite library, watchlist, half-star ratings, and flexible viewing history (`Milestones 1–2.1`). Cloud sync, live TMDB gateway, and episode-level TV tracking remain scheduled for upcoming milestones.',
        '',
      ]
    : []),
  previousTag
    ? `Changes since \`${previousTag}\`:`
    : 'Highlights in this release:',
  '',
];

if (commits.length > 0) {
  for (const entry of commits) {
    lines.push(`- ${entry}`);
  }
} else {
  lines.push(`- Official signed Android release build for Afterglow ${parsed.tag}.`);
}

lines.push(
  '',
  '### Android Package & Integrity Verification',
  '',
  '| Property | Value |',
  '| :--- | :--- |',
  `| **Version** | \`${parsed.versionName}\` (\`versionCode ${parsed.buildNumber}\`) |`,
  `| **Package ID** | \`${ANDROID_PACKAGE_ID}\` |`,
  `| **Minimum Android** | ${ANDROID_MIN_VERSION_LABEL} |`,
  `| **APK Asset** | \`${apkName}\` (${apkSizeLabel}) |`,
  `| **SHA-256** | \`${sha256 || 'pending-artifact-hash'}\` |`,
  '',
  'Verify your downloaded APK before installing:',
  '',
  '```bash',
  `sha256sum -c ${apkName}.sha256`,
  '```',
  '',
);

const markdown = lines.join('\n');
if (args.out) {
  writeFileSync(args.out, markdown, 'utf8');
} else {
  process.stdout.write(markdown);
}
