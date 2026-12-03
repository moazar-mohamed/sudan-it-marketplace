// Where a visitor goes back to after signing in: the page that asked for the
// account (checkout, a chat, favourites), carried in `?next=`.

const SIGN_IN_PAGES = ['/login', '/register', '/forgot-password'];

/** The company form, for someone who pressed its own sign-in button (JoinCompanyPage). */
export const JOIN_COMPANY_NEXT = '/join-company?apply=1';

/** A path on this site only (never another site, never a sign-in page); '/' otherwise. */
export function safeNext(raw: string | null | undefined): string {
  if (!raw || !raw.startsWith('/') || raw.startsWith('//') || raw.startsWith('/\\')) return '/';
  const path = raw.split(/[?#]/)[0];
  if (SIGN_IN_PAGES.includes(path)) return '/';
  // An old or remembered sign-in link to the company form must not take a
  // customer there: only the form's own button does.
  if (path === '/join-company' && raw !== JOIN_COMPANY_NEXT) return '/';
  return raw;
}

/** A sign-in link that carries the company form without its own button having been pressed. */
export function isStaleJoinLink(raw: string | null | undefined): boolean {
  return !!raw && raw.split(/[?#]/)[0] === '/join-company' && raw !== JOIN_COMPANY_NEXT;
}

/** [page] ('/login', '/register'...) that comes back to [next] afterwards. */
export function withNext(page: string, next: string | null | undefined): string {
  const back = safeNext(next);
  return back === '/' ? page : `${page}?next=${encodeURIComponent(back)}`;
}

/** The sign-in page that comes back to [next] afterwards. */
export const loginPath = (next: string | null | undefined): string => withNext('/login', next);

/**
 * The pages behind an account (App.tsx, inside RequireAccount). A signed-out
 * visitor sent to one of them is sent straight back to the sign-in page.
 */
const ACCOUNT_PAGES = ['/profile', '/favorites', '/notifications', '/reports', '/checkout', '/orders', '/chats', '/service-request', '/requests'];

/**
 * Where «العودة إلى المتجر» on a sign-in page leads: the shop page the visitor
 * came from, never a page that needs the account they do not have yet (that
 * page sends them back to the sign-in page, so the button seemed to do
 * nothing). A checkout goes back to its product; anything else to the home page.
 */
export function storeBackPath(next: string | null | undefined): string {
  const safe = safeNext(next);
  const path = safe.split(/[?#]/)[0];
  const checkout = /^\/checkout\/([^/]+)$/.exec(path);
  if (checkout) return `/product/${checkout[1]}`;
  return ACCOUNT_PAGES.some((p) => path === p || path.startsWith(`${p}/`)) ? '/' : safe;
}

