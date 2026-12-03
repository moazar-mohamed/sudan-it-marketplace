import { useCallback } from 'react';
import type { ReactNode } from 'react';
import { Navigate, Outlet, useLocation, useNavigate, useSearchParams } from 'react-router-dom';
import { useAuth } from '../auth';
import { useCatalog } from '../data/DataProvider';
import { isStaleJoinLink, loginPath, safeNext } from '../data/nextPath';

/**
 * The pages that need an account (checkout, orders, chats...). A visitor who
 * opens one signs in first and then comes back to it, with its query, so a
 * checkout keeps its product and quantity.
 */
export function RequireAccount() {
  const { profile } = useCatalog();
  const { pathname, search } = useLocation();
  if (!profile) return <Navigate to={loginPath(pathname + search)} replace />;
  return <Outlet />;
}

/** The sign-in pages, for visitors only: once signed in, back to `?next=`. */
export function SignedOutOnly({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [params] = useSearchParams();
  const { pathname } = useLocation();
  const next = params.get('next');
  if (user) return <Navigate to={safeNext(next)} replace />;
  // A remembered link to the company form is not a reason to ask for an account:
  // the company panel's button (/register) opens the form's page, the rest the home.
  if (isStaleJoinLink(next)) return <Navigate to={pathname === '/register' ? '/join-company' : '/'} replace />;
  return <>{children}</>;
}

/** For a button that needs an account: a visitor is sent to sign in and back here. */
export function useAskToSignIn(): () => void {
  const navigate = useNavigate();
  const { pathname, search } = useLocation();
  return useCallback(() => navigate(loginPath(pathname + search)), [navigate, pathname, search]);
}
