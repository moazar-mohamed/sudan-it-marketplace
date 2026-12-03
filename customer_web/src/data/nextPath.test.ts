import { describe, expect, it } from 'vitest';
import { isStaleJoinLink, JOIN_COMPANY_NEXT, loginPath, safeNext, storeBackPath, withNext } from './nextPath';

describe('safeNext', () => {
  it('keeps a page of this site with its query', () => {
    expect(safeNext('/checkout/p1?qty=3')).toBe('/checkout/p1?qty=3');
    expect(safeNext('/chats?product=p1')).toBe('/chats?product=p1');
  });

  it('never leaves the site', () => {
    expect(safeNext('https://evil.example')).toBe('/');
    expect(safeNext('//evil.example/x')).toBe('/');
    expect(safeNext('/\\evil.example')).toBe('/');
    expect(safeNext('javascript:alert(1)')).toBe('/');
  });

  it('never goes back to a sign-in page', () => {
    expect(safeNext('/login')).toBe('/');
    expect(safeNext('/register?next=/orders')).toBe('/');
    expect(safeNext('/forgot-password')).toBe('/');
  });

  it('opens the company form only from its own button', () => {
    expect(safeNext('/join-company')).toBe('/');
    expect(safeNext('/join-company?x=1')).toBe('/');
    expect(loginPath('/join-company')).toBe('/login');
    expect(safeNext(JOIN_COMPANY_NEXT)).toBe(JOIN_COMPANY_NEXT);
    expect(isStaleJoinLink('/join-company')).toBe(true);
    expect(isStaleJoinLink(JOIN_COMPANY_NEXT)).toBe(false);
    expect(isStaleJoinLink('/orders')).toBe(false);
    expect(isStaleJoinLink(null)).toBe(false);
  });

  it('is the home page when there is nothing', () => {
    expect(safeNext(null)).toBe('/');
    expect(safeNext(undefined)).toBe('/');
    expect(safeNext('')).toBe('/');
  });
});

describe('loginPath / withNext', () => {
  it('carries the page to come back to', () => {
    expect(loginPath('/checkout/p1?qty=3')).toBe('/login?next=%2Fcheckout%2Fp1%3Fqty%3D3');
    expect(withNext('/register', '/orders')).toBe('/register?next=%2Forders');
  });

  it('drops a next that is only the home page or unsafe', () => {
    expect(loginPath('/')).toBe('/login');
    expect(loginPath('https://evil.example')).toBe('/login');
    expect(withNext('/register', null)).toBe('/register');
  });
});

describe('storeBackPath («العودة إلى المتجر» on a sign-in page)', () => {
  it('never leads to a page that needs an account (it would bounce back to sign-in)', () => {
    expect(storeBackPath(JOIN_COMPANY_NEXT)).toBe(JOIN_COMPANY_NEXT); // the page itself is public
    expect(storeBackPath('/orders')).toBe('/');
    expect(storeBackPath('/orders/abc')).toBe('/');
    expect(storeBackPath('/chats?company=c1')).toBe('/');
    expect(storeBackPath('/favorites')).toBe('/');
    expect(storeBackPath('/reports/new')).toBe('/');
  });

  it('a checkout goes back to its product', () => {
    expect(storeBackPath('/checkout/p1?qty=3')).toBe('/product/p1');
  });

  it('a shop page is kept as it was', () => {
    expect(storeBackPath('/product/p1')).toBe('/product/p1');
    expect(storeBackPath('/browse?kind=services')).toBe('/browse?kind=services');
    expect(storeBackPath('/')).toBe('/');
    expect(storeBackPath('/ordersx')).toBe('/ordersx');
    expect(storeBackPath('https://evil.example')).toBe('/');
  });
});
