#!/usr/bin/env node
// Variant-compliance audit for the 7 design variants under
// app/lib/screens/. Greps for forbidden patterns that prove a variant
// is bypassing the project's design system (and therefore won't
// theme cleanly when the user changes AppColors mid-build).
//
// Forbidden patterns (per design-implementation.txt § design-system-constants):
//   - Hardcoded color literals: Colors.white, Colors.black, Colors.grey[N]
//     (use Theme.of(context).colorScheme.* or AppColors.*)
//   - Magic-number spacing: EdgeInsets with raw 16/24/32 (use AppSpacing)
//   - Magic-number radius: BorderRadius.circular(N) (use AppRadii)
//
// Exit codes:
//   0 — all variant files compliant
//   1 — one or more violations found (printed per-file)
//
// Usage:
//   node scripts/verify-variant-compliance.cjs [--strict]
// --strict treats magic-number warnings as errors too.

const fs = require('fs');
const path = require('path');

const SCREENS_ROOT = path.join(__dirname, '..', 'lib', 'screens');
const VARIANTS = ['bold', 'minimal', 'classic', 'dark', 'playful', 'luxury', 'glass'];

const COLOR_RE = /\bColors\.(white|black|grey|red|blue|green|orange|yellow|purple|pink|teal|cyan|indigo|amber|deepPurple|lightBlue|lightGreen|deepOrange|brown|blueGrey)\b(?!\.transparent)/;
const COLOR_TRANSPARENT_OK_RE = /\bColors\.transparent\b/;
const COLOR_HEX_RE = /\bColor\(0x[0-9a-fA-F]{8}\)/;
const RAW_PADDING_RE = /\bEdgeInsets\.(all|symmetric|fromLTRB|only)\(\s*[0-9]/;
const RAW_RADIUS_RE = /\bBorderRadius\.circular\(\s*[0-9]/;

// Inline opt-out: line containing "allow-color-literal: <reason>" (checked
// against the RAW line before comment-strip) skips color-literal checks for
// that line. Used for legitimate cases where a hard-coded color is the
// design (BoxShadow black, glass-effect white-on-gradient via semantic
// token expansion, etc.). The reason is required so the intent is recorded
// for future audits.
const ALLOW_COLOR_RE = /\/\/\s*allow-color-literal:\s*\S+/;

const strict = process.argv.includes('--strict');

let totalErrors = 0;
let totalWarnings = 0;

const findings = [];

function scanFile(filePath) {
  const rel = path.relative(SCREENS_ROOT, filePath);
  const content = fs.readFileSync(filePath, 'utf-8');
  const lines = content.split('\n');
  const issues = [];

  lines.forEach((rawLine, idx) => {
    // Honour explicit opt-out BEFORE stripping comments — the marker has to
    // survive comment-strip, otherwise allowlist would always be invisible.
    const colorAllowed = ALLOW_COLOR_RE.test(rawLine);
    // Strip line-comments before matching so docs/notes don't count.
    const line = rawLine.replace(/\/\/.*$/, '');
    if (!line.trim()) return;

    if (!colorAllowed && COLOR_RE.test(line) && !COLOR_TRANSPARENT_OK_RE.test(line)) {
      issues.push({ severity: 'error', lineNum: idx + 1, line: line.trim(), reason: 'hardcoded Colors.* literal' });
    }
    if (!colorAllowed && COLOR_HEX_RE.test(line)) {
      issues.push({ severity: 'error', lineNum: idx + 1, line: line.trim(), reason: 'hardcoded Color(0xFF...) literal' });
    }
    if (RAW_PADDING_RE.test(line)) {
      issues.push({ severity: 'warn', lineNum: idx + 1, line: line.trim(), reason: 'raw EdgeInsets number — use AppSpacing.*' });
    }
    if (RAW_RADIUS_RE.test(line)) {
      issues.push({ severity: 'warn', lineNum: idx + 1, line: line.trim(), reason: 'raw BorderRadius.circular number — use AppRadii.*' });
    }
  });

  return { rel, issues };
}

function walkDir(dir) {
  const entries = fs.readdirSync(dir, { withFileTypes: true });
  const files = [];
  for (const entry of entries) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) {
      files.push(...walkDir(full));
    } else if (entry.name.endsWith('.dart')) {
      const isVariantFile = VARIANTS.some((v) => entry.name.includes(`_${v}.dart`));
      if (isVariantFile) files.push(full);
    }
  }
  return files;
}

function reportFile({ rel, issues }) {
  if (!issues.length) return;
  findings.push(rel);
  console.log(`\n${rel}`);
  for (const issue of issues) {
    const tag = issue.severity === 'error' ? '\x1b[31mERROR\x1b[0m' : '\x1b[33mwarn \x1b[0m';
    console.log(`  ${tag} L${issue.lineNum}  ${issue.reason}`);
    console.log(`         ${issue.line.length > 100 ? issue.line.slice(0, 100) + '...' : issue.line}`);
    if (issue.severity === 'error') totalErrors += 1;
    else totalWarnings += 1;
  }
}

function main() {
  if (!fs.existsSync(SCREENS_ROOT)) {
    console.error(`Screens root not found: ${SCREENS_ROOT}`);
    process.exit(2);
  }
  const files = walkDir(SCREENS_ROOT);
  console.log(`Scanning ${files.length} variant-files in lib/screens/...\n`);

  for (const file of files) {
    reportFile(scanFile(file));
  }

  console.log(`\n${'='.repeat(60)}`);
  console.log(`Summary: ${totalErrors} errors, ${totalWarnings} warnings across ${findings.length}/${files.length} files.`);
  const exitCode = totalErrors > 0 || (strict && totalWarnings > 0) ? 1 : 0;
  process.exit(exitCode);
}

main();
