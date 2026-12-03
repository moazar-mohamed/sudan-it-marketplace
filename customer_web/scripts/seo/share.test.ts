import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { describe, expect, it } from 'vitest';
import { pageWithCard, shareCards } from './share.mjs';

const now = new Date('2026-11-27T12:00:00Z');
const data = {
  companies: [
    { id: 'c1', name: 'Sudan Print Hub', status: 'active', description: 'Printers', logoUrl: '' },
    { id: 'c2', name: 'Closed Co', status: 'inactive' },
  ],
  products: [
    { id: 'p1', name: 'Brother DCP-L2540DW', companyId: 'c1', price: 380000, stockCount: 3, description: 'Laser printer', imageUrls: ['https://img.example/p1.jpg'] },
    { id: 'p2', name: 'On offer', companyId: 'c1', price: 100000, offerPrice: 80000, offerEndsAt: '2026-12-01T00:00:00Z', stockCount: 1 },
    { id: 'p3', name: 'Sold out', companyId: 'c1', price: 1, stockCount: 0 },
    { id: 'p4', name: 'Hidden', companyId: 'c1', price: 1, stockCount: 2, hidden: true },
    { id: 'p5', name: 'Of a closed company', companyId: 'c2', price: 1, stockCount: 2 },
  ],
  services: [
    { id: 's1', name: 'صيانة الطابعات', isActive: true },
    { id: 's2', name: 'Nobody offers it', isActive: true },
  ],
  company_services: [{ companyId: 'c1', serviceId: 's1', isActive: true, price: 15000 }],
};

describe('share cards', () => {
  const cards = shareCards(data, { now });
  const card = (path: string) => cards.find((c) => c.path === path);

  it('a product shows its name, its price now, its company and its picture', () => {
    expect(card('/product/p1')).toMatchObject({
      title: 'Brother DCP-L2540DW',
      image: 'https://img.example/p1.jpg',
    });
    expect(card('/product/p1')?.description).toBe('380,000 ج.س · Sudan Print Hub · Laser printer');
    expect(card('/product/p2')?.description).toContain('80,000 ج.س');
  });

  it('only what a visitor can see gets a card', () => {
    for (const p of ['/product/p3', '/product/p4', '/product/p5', '/company/c2', '/service/s2']) {
      expect(card(p)).toBeUndefined();
    }
  });

  it('a company counts its products; a service starts from the cheapest price', () => {
    expect(card('/company/c1')?.description).toContain('2 منتج');
    expect(card('/service/s1')?.description).toBe('يبدأ من 15,000 ج.س · Sudan Print Hub');
  });
});

describe('the share page', () => {
  const html = readFileSync(fileURLToPath(new URL('../../index.html', import.meta.url)), 'utf8');

  it("puts the item's tags in the site's own page", () => {
    const page = pageWithCard(
      html,
      { path: '/product/p1', title: 'Brother "DCP"', description: '380,000 ج.س', image: 'https://img.example/p1.jpg' },
      'https://sictm.net',
    );
    expect(page).toContain('<meta property="og:title" content="Brother &quot;DCP&quot;" />');
    expect(page).toContain('<meta property="og:url" content="https://sictm.net/product/p1" />');
    expect(page).toContain('<meta property="og:image" content="https://img.example/p1.jpg" />');
    expect(page).toContain('<meta property="og:type" content="product" />');
    expect(page).toContain('summary_large_image');
    expect(page).not.toContain('og:image:width');
    expect(page).toContain('<title>Brother &quot;DCP&quot; | سوق السودان للتقنية</title>');
    // The rest of the page (the app itself) is untouched.
    expect(page).toContain('<div id="root">');
  });

  it('without a picture it keeps the logo', () => {
    const page = pageWithCard(html, { path: '/service/s1', title: 'صيانة', description: 'x', image: '' }, 'https://sictm.net/');
    expect(page).toContain('<meta property="og:image" content="https://sictm.net/og-logo.png" />');
    expect(page).toContain('og:image:width');
  });
});
