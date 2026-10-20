#!/usr/bin/env node
/**
 * Stand-in for shopify-email-syncer in the VHS demo.
 *
 * A real run drives a logged-in Chrome against a live store, which a terminal
 * recording can neither show nor reproduce. This replays it against a fake
 * Admin kept in $DEMO_ADMIN (one <handle>.liquid body and one <handle>.subject
 * per template), comparing and writing exactly as the real tool would and
 * printing its exact output lines. --help and --version go to the real tool.
 */

import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const args = process.argv.slice(2);
const REAL = path.join(path.dirname(fileURLToPath(import.meta.url)), '..', 'bin', 'shopify-email-syncer.mjs');

if (args.includes('--help') || args.includes('--version')) {
  process.exit(spawnSync(process.execPath, [REAL, ...args], { stdio: 'inherit' }).status);
}

const flag = (name) => {
  const i = args.indexOf(`--${name}`);
  return i === -1 ? null : (args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : true);
};
const store = flag('store');
const TEMPLATES_DIR = path.resolve(flag('templates'));
const dryRun = flag('dry-run') !== null;
const sendTest = flag('send-test') !== null;
const only = flag('only');
const ADMIN = process.env.DEMO_ADMIN;

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const normalize = (s) => (s ?? '').replace(/\r\n/g, '\n').trim();
function parseSubject(fileContent) {
  const header = fileContent.split('{% endcomment %}')[0] ?? '';
  const match = header.match(/^\s*Subject:\s*(.+)\s*$/m);
  return match ? match[1].replace(/\{%-?\s*(end)?raw\s*-?%\}/g, '').trim() : null;
}

const TEMPLATES = {};
for (const file of readdirSync(TEMPLATES_DIR).filter((f) => f.endsWith('.liquid')).sort()) {
  TEMPLATES[file.replace(/\.liquid$/, '').replace(/-/g, '_')] = file;
}
let handles = Object.keys(TEMPLATES);
if (only && only !== true) {
  const wanted = only.split(',').map((s) => s.trim());
  handles = handles.filter((h) => wanted.includes(h) || wanted.includes(TEMPLATES[h]));
}

console.log(`Opening admin for ${store} — log in in the browser window if asked.`);
await sleep(1400);
console.log('Session OK.\n');

const results = { updated: [], skipped: [], failed: [], testsSent: [], testsFailed: [] };
const adminFile = (handle, ext) => path.join(ADMIN, `${handle}.${ext}`);

async function maybeSendTest(label, handle) {
  if (!sendTest) return;
  await sleep(700);
  console.log(`  ✉ ${label}: test email sent to the logged-in staff account`);
  results.testsSent.push(handle);
}

for (const handle of handles) {
  const file = TEMPLATES[handle];
  const label = `${handle} (${file})`;
  const raw = readFileSync(path.join(TEMPLATES_DIR, file), 'utf8');
  const body = normalize(raw);
  const subject = parseSubject(raw);
  await sleep(dryRun ? 650 : 900);

  const current = normalize(readFileSync(adminFile(handle, 'liquid'), 'utf8'));
  const currentSubject = normalize(readFileSync(adminFile(handle, 'subject'), 'utf8'));
  const bodyDiffers = current !== body;
  const subjectDiffers = subject !== null && currentSubject !== subject;

  if (!bodyDiffers && !subjectDiffers) {
    console.log(`= ${label}: already current, skipped`);
    results.skipped.push(handle);
    await maybeSendTest(label, handle);
    continue;
  }

  const parts = [
    bodyDiffers && `body (admin ${current.length} vs local ${body.length} chars)`,
    subjectDiffers && `subject ("${currentSubject}" → "${subject}")`,
  ].filter(Boolean).join(' + ');

  if (dryRun) {
    console.log(`~ ${label}: DIFFERS — would update ${parts}`);
    results.updated.push(handle);
    await maybeSendTest(label, handle);
    continue;
  }

  await sleep(2200);

  writeFileSync(adminFile(handle, 'liquid'), body);
  if (subject !== null) writeFileSync(adminFile(handle, 'subject'), subject);
  const via = bodyDiffers ? 'codemirror6' : null;
  console.log(`+ ${label}: updated ${parts} & saved${via ? ` (via ${via})` : ''}`);
  results.updated.push(handle);
  await maybeSendTest(label, handle);
}

console.log(`\n${dryRun ? 'Dry run' : 'Done'}: ${results.updated.length} ${dryRun ? 'differing' : 'updated'}, ${results.skipped.length} already current, ${results.failed.length} failed.`);
if (sendTest) console.log(`Test emails: ${results.testsSent.length} sent, ${results.testsFailed.length} failed — check the inbox of the logged-in staff account.`);
console.log('Subjects are parsed from each file\'s {% comment %} header and pasted along with the body.');
process.exit(0);
