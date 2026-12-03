#!/usr/bin/env node
// Runs after `vite build`: writes dist/product/<id>.html (and the same
// for companies and services) — the built site page with that item's share
// card in its head — from dist/catalog/share.json, which `npm run seo` writes.
// Without share.json (seo never run) it does nothing. Hosting serves
// /product/<id> from product/<id>.html (cleanUrls in firebase.customer.json),
// with no redirect; any other link still falls through to the site's page.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { pageWithCard } from './share.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const DIST = resolve(here, '../../dist');
const cardsFile = join(DIST, 'catalog', 'share.json');

if (!existsSync(cardsFile)) {
  console.log('share pages: no catalog/share.json (run "npm run seo" first); none written');
  process.exit(0);
}
const { siteUrl, cards } = JSON.parse(readFileSync(cardsFile, 'utf8'));
const html = readFileSync(join(DIST, 'index.html'), 'utf8');
let written = 0;
for (const card of cards) {
  if (!/^\/(product|company|service)\/[A-Za-z0-9_-]+$/.test(card.path)) continue;
  const target = join(DIST, `${card.path}.html`);
  if (!target.startsWith(DIST)) continue;
  mkdirSync(dirname(target), { recursive: true });
  writeFileSync(target, pageWithCard(html, card, siteUrl), 'utf8');
  written++;
}
console.log(`share pages: ${written} written`);
