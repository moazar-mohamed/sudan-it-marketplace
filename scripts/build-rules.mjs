// firestore.source.rules (with the explanations) is the file to edit.
// This makes firestore.rules from it, the one that is deployed and tested: the
// same rules without the comment lines, well under Firebase's 256 KB limit.
//   node scripts/build-rules.mjs          makes it
//   node scripts/build-rules.mjs --check  fails when it is out of date
import fs from 'node:fs';

const src = new URL('../firestore.source.rules', import.meta.url);
const dst = new URL('../firestore.rules', import.meta.url);
const HEADER = '// Made from firestore.source.rules by scripts/build-rules.mjs: edit that file.';

const kept = fs.readFileSync(src, 'utf8').replaceAll('\r\n', '\n').split('\n')
  .filter((line) => !line.trim().startsWith('//'));
const body = kept.filter((line, i) => line.trim() !== '' || (kept[i - 1] ?? '').trim() !== '');
const out = [HEADER, ...body].join('\n');

if (process.argv.includes('--check')) {
  const now = fs.existsSync(dst) ? fs.readFileSync(dst, 'utf8').replaceAll('\r\n', '\n') : '';
  if (now !== out) {
    console.error('firestore.rules is out of date: run node scripts/build-rules.mjs');
    process.exit(1);
  }
} else {
  fs.writeFileSync(dst, out);
}
console.log('firestore.rules', Buffer.byteLength(out), 'bytes');
