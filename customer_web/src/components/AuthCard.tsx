import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../auth';
import { storeBackPath } from '../data/nextPath';
import { LanguageSwitch } from './LanguageSwitch';
import { PageTitle } from './PageTitle';
import { t } from '../i18n';

/**
 * The centred card of every screen outside the shop: sign-in and account states.
 * Laid out like the sign-in card of the company panel and the other portals:
 * logo, title and a short line in one row on top.
 * [back]: on a sign-in page, the shop page a visitor can go back to without an account.
 */
export function AuthCard({ title, subtitle, back, children }: { title: string; subtitle?: string; back?: string; children: ReactNode }) {
  const { user } = useAuth();
  return (
    <div className="login">
      <div className="login-card">
        <PageTitle title={title} />
        <div className="auth-head">
          <span className="brand-mark brand-logo"><picture><source srcSet="/logo-88.webp" type="image/webp" /><img src="/logo-88.png" alt={t('سوق السودان للتقنية')} width="44" height="44" /></picture></span>
          <div>
            <h1 className="auth-title">{title}</h1>
            {subtitle && <p className="auth-sub">{subtitle}</p>}
          </div>
        </div>
        {children}
        {!user && (
          <div className="auth-alt">
            {back !== undefined && <Link to={storeBackPath(back)} className="auth-link">{t('العودة إلى المتجر')}</Link>}
            <LanguageSwitch />
          </div>
        )}
      </div>
    </div>
  );
}
