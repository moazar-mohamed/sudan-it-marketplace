// The share cards: what WhatsApp, Telegram and Facebook show for a link to a
// product, a company or a service. Link previewers read the page before any
// script runs, so each of these links gets its own copy of the site's page
// with these tags (written after the build by share-pages.mjs).

const SITE_NAME = 'سوق السودان للتقنية';

const str = (v) => (typeof v === 'string' ? v.trim() : '');
const num = (v) => (typeof v === 'number' && Number.isFinite(v) ? v : null);
const date = (v) => (v instanceof Date ? v : typeof v === 'string' && v ? new Date(v) : null);

/** 380000 → "380,000 ج.س" (as the site writes a price). */
export const priceText = (n) => `${Math.round(n).toLocaleString('en-US')} ج.س`;

/** The price a customer pays now: the offer while it runs, else the price (null: on request). */
function salePrice(p, now) {
  const price = num(p.price);
  const offer = num(p.offerPrice);
  if (price !== null && offer !== null && offer > 0 && offer < price) {
    const ends = date(p.offerEndsAt);
    if (ends === null || ends.getTime() > now.getTime()) return offer;
  }
  return price;
}

const short = (text, max) => (text.length > max ? `${text.slice(0, max - 1)}…` : text);
const join = (...parts) => parts.filter((p) => p !== '').join(' · ');

/**
 * One card per product, company and service a visitor can see:
 * { path, title, description, image } (image '' = the site's logo).
 */
export function shareCards(data, { now = new Date() } = {}) {
  const companies = new Map(
    (data.companies ?? [])
      .filter((c) => !['pending', 'rejected', 'inactive'].includes(c.status) && str(c.name) !== '')
      .map((c) => [c.id, c]),
  );
  const cards = [];

  const productsOf = new Map();
  for (const p of data.products ?? []) {
    if (p.hidden === true || p.status === 'draft' || p.status === 'archived') continue;
    if (!(num(p.stockCount) > 0) || str(p.name) === '') continue;
    const companyId = str(p.companyId);
    if (companyId !== '' && !companies.has(companyId)) continue;
    productsOf.set(companyId, (productsOf.get(companyId) ?? 0) + 1);
    const price = salePrice(p, now);
    const images = Array.isArray(p.imageUrls) ? p.imageUrls.filter((u) => typeof u === 'string' && u !== '') : [];
    cards.push({
      path: `/product/${p.id}`,
      title: str(p.name),
      description: short(
        join(
          price === null ? 'تواصل لمعرفة السعر' : priceText(price),
          str(companies.get(companyId)?.name) || str(p.companyName),
          str(p.description),
        ),
        200,
      ),
      image: images[0] ?? str(p.imageUrl),
    });
  }

  for (const c of companies.values()) {
    const count = productsOf.get(c.id) ?? 0;
    cards.push({
      path: `/company/${c.id}`,
      title: str(c.name),
      description: short(join(count > 0 ? `${count} منتج` : '', str(c.description), SITE_NAME), 200),
      image: str(c.logoUrl),
    });
  }

  // A catalogue service, from the cheapest price among the companies offering it.
  const offers = new Map();
  for (const l of data.company_services ?? []) {
    if (l.isActive !== true || !companies.has(str(l.companyId))) continue;
    const list = offers.get(str(l.serviceId)) ?? [];
    list.push(l);
    offers.set(str(l.serviceId), list);
  }
  for (const s of data.services ?? []) {
    if (s.isActive !== true || str(s.name) === '') continue;
    const list = offers.get(s.id) ?? [];
    if (list.length === 0) continue;
    const prices = list.map((l) => salePrice(l, now)).filter((n) => n !== null);
    const from = prices.length > 0 ? Math.min(...prices) : null;
    cards.push({
      path: `/service/${s.id}`,
      title: str(s.name),
      description: short(
        join(
          from === null ? 'تواصل لمعرفة السعر' : `يبدأ من ${priceText(from)}`,
          list.length === 1 ? str(companies.get(str(list[0].companyId))?.name) : `${list.length} شركات`,
          str(s.description),
        ),
        200,
      ),
      image: '',
    });
  }
  return cards;
}

const esc = (s) =>
  String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

/**
 * The site's built page ([html]) with [card]'s tags in its head: the title,
 * the description, Open Graph and Twitter. Everything else is untouched, so a
 * person opening the link gets the same site.
 */
export function pageWithCard(html, card, siteUrl) {
  const base = siteUrl.replace(/\/+$/, '');
  const url = `${base}${card.path}`;
  const image = card.image || `${base}/og-logo.png`;
  const title = `${card.title} | ${SITE_NAME}`;
  const set = (pattern, replacement) => {
    if (!pattern.test(html)) throw new Error(`share page: the built page has no ${pattern}`);
    html = html.replace(pattern, replacement);
  };
  set(/<title>[\s\S]*?<\/title>/, `<title>${esc(title)}</title>`);
  set(/<meta name="description" content="[^"]*"\s*\/?>/, `<meta name="description" content="${esc(card.description)}" />`);
  set(/<meta property="og:type" content="[^"]*"\s*\/?>/, `<meta property="og:type" content="${card.path.startsWith('/product/') ? 'product' : 'website'}" />`);
  set(/<meta property="og:title" content="[^"]*"\s*\/?>/, `<meta property="og:title" content="${esc(card.title)}" />`);
  set(/<meta property="og:description" content="[^"]*"\s*\/?>/, `<meta property="og:description" content="${esc(card.description)}" />`);
  set(/<meta property="og:url" content="[^"]*"\s*\/?>/, `<meta property="og:url" content="${esc(url)}" />`);
  set(/<meta property="og:image" content="[^"]*"\s*\/?>/, `<meta property="og:image" content="${esc(image)}" />`);
  set(/<meta property="og:image:alt" content="[^"]*"\s*\/?>/, `<meta property="og:image:alt" content="${esc(card.title)}" />`);
  set(/<meta name="twitter:title" content="[^"]*"\s*\/?>/, `<meta name="twitter:title" content="${esc(card.title)}" />`);
  set(/<meta name="twitter:description" content="[^"]*"\s*\/?>/, `<meta name="twitter:description" content="${esc(card.description)}" />`);
  set(/<meta name="twitter:image" content="[^"]*"\s*\/?>/, `<meta name="twitter:image" content="${esc(image)}" />`);
  if (card.image) {
    // The logo's size no longer applies; a product's own picture shows large.
    html = html.replace(/\s*<meta property="og:image:(width|height)" content="[^"]*"\s*\/?>/g, '');
    html = html.replace(/<meta name="twitter:card" content="[^"]*"\s*\/?>/, '<meta name="twitter:card" content="summary_large_image" />');
  }
  return html;
}
