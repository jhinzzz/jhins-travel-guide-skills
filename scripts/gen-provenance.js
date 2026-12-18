#!/usr/bin/env node
'use strict';
// gen-provenance.js — deterministically generate evals/<skill>/provenance.md
// from evals/<skill>/test-prompts.json.
//
//   node scripts/gen-provenance.js           regenerate all provenance.md files
//   node scripts/gen-provenance.js --check   exit 1 if any provenance.md has drifted

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..');
const CHECK_ONLY = process.argv.includes('--check');

function renderProvenance(skillName, cases) {
  // Map file -> anchor -> Set(caseId)
  const byFile = new Map();
  let totalRefs = 0;

  for (const c of cases) {
    const refs = (c.assertions && c.assertions.rule_refs) || [];
    for (const raw of refs) {
      totalRefs++;
      const m = raw.match(/^(\S+)(?:\s+(.*))?$/);
      if (!m) continue;
      const file = m[1];
      const anchor = (m[2] && m[2].trim()) || '(whole file)';
      if (!byFile.has(file)) byFile.set(file, new Map());
      const ancMap = byFile.get(file);
      if (!ancMap.has(anchor)) ancMap.set(anchor, new Set());
      ancMap.get(anchor).add(c.id);
    }
  }

  // Sort files: SKILL.md first, then references alphabetically, then deep/*, then assets/*
  const rank = (f) => {
    if (f === 'SKILL.md') return `0_${f}`;
    if (f.startsWith('deep/')) return `2_${f}`;
    if (f.startsWith('assets/')) return `3_${f}`;
    return `1_${f}`;
  };
  const files = Array.from(byFile.keys()).sort((a, b) => rank(a).localeCompare(rank(b)));

  // Check uncovered reference/*.md files in skills/<skill>/references/
  const refDir = path.join(ROOT, 'skills', skillName, 'references');
  const uncovered = [];
  if (fs.existsSync(refDir)) {
    for (const entry of fs.readdirSync(refDir).sort()) {
      if (entry.endsWith('.md') && !byFile.has(entry)) {
        uncovered.push(entry);
      }
    }
  }

  const lines = [
    '# Provenance (Auto-Generated)',
    '',
    'Reverse index: **which test case exercises which rule**.',
    '',
    '> Do not edit by hand. Regenerate with `node scripts/gen-provenance.js` after editing `test-prompts.json`. Verified automatically by `scripts/check-provenance.sh`.',
    '',
    `- **Skill**: \`${skillName}\``,
    `- **Test cases**: ${cases.length}`,
    `- **Rule references**: ${totalRefs}`,
    `- **Uncovered reference files**: ${uncovered.length ? uncovered.map((f) => `\`${f}\``).join(', ') : 'none (100% file coverage)'}`,
    '',
    '## Index',
    '',
  ];

  for (const file of files) {
    lines.push(`### ${file}`, '', '| Anchor | Cases |', '|---|---|');
    const ancMap = byFile.get(file);
    const anchors = Array.from(ancMap.keys()).sort((a, b) => a.localeCompare(b, 'en', { numeric: true }));
    for (const anc of anchors) {
      const ids = Array.from(ancMap.get(anc)).sort((a, b) => a - b).join(', ');
      lines.push(`| ${anc} | ${ids} |`);
    }
    lines.push('');
  }

  return lines.join('\n');
}

function main() {
  const evalsRoot = path.join(ROOT, 'evals');
  if (!fs.existsSync(evalsRoot)) {
    console.error('ERROR: evals/ directory not found');
    process.exit(1);
  }

  let drifted = 0;
  for (const skillName of fs.readdirSync(evalsRoot).sort()) {
    const dir = path.join(evalsRoot, skillName);
    if (!fs.statSync(dir).isDirectory()) continue;
    const promptsPath = path.join(dir, 'test-prompts.json');
    if (!fs.existsSync(promptsPath)) continue;

    const cases = JSON.parse(fs.readFileSync(promptsPath, 'utf8'));
    const expected = renderProvenance(skillName, cases);
    const outPath = path.join(dir, 'provenance.md');

    if (CHECK_ONLY) {
      const actual = fs.existsSync(outPath) ? fs.readFileSync(outPath, 'utf8') : '';
      if (actual !== expected) {
        console.error(`ERROR: evals/${skillName}/provenance.md is out of date — run: node scripts/gen-provenance.js`);
        drifted++;
      } else {
        console.log(`  evals/${skillName}/provenance.md  OK (in sync)`);
      }
    } else {
      fs.writeFileSync(outPath, expected, 'utf8');
      console.log(`Generated evals/${skillName}/provenance.md (${cases.length} cases)`);
    }
  }

  if (CHECK_ONLY && drifted > 0) process.exit(1);
}

main();
