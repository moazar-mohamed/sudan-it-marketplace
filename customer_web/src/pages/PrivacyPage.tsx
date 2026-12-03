import { Link } from 'react-router-dom';
import { PageTitle } from '../components/PageTitle';
import { formatDate } from '../data/format';
import { POLICY_EMAIL, POLICY_UPDATED, privacyPolicy } from '../data/privacy';
import type { PolicySection } from '../data/privacy';
import { language, t } from '../i18n';

function Section({ section }: { section: PolicySection }) {
  const rows = section.lines.filter((l) => l.includes(' | ')).map((l) => l.split(' | '));
  const items = section.lines.filter((l) => l.startsWith('- '));
  const paragraphs = section.lines.filter((l) => !l.includes(' | ') && !l.startsWith('- '));
  // A lead-in sentence comes before the list (section 6), the rest after it.
  const lead = items.length > 0 && !section.lines[0].startsWith('- ') ? paragraphs.slice(0, 1) : [];
  const rest = paragraphs.slice(lead.length);
  return (
    <section className="tile">
      {section.title && <h2>{section.title}</h2>}
      {lead.map((p) => <p key={p} className="prose">{p}</p>)}
      {rows.length > 0 && (
        <dl className="policy-list">
          {rows.map(([what, why]) => (
            <div key={what}>
              <dt>{what}</dt>
              <dd>{why}</dd>
            </div>
          ))}
        </dl>
      )}
      {items.length > 0 && <ul className="delete-list">{items.map((i) => <li key={i}>{i.slice(2)}</li>)}</ul>}
      {rest.map((p) => <p key={p} className="prose">{p}</p>)}
    </section>
  );
}

/** Open to everyone: the app and Google Play link here. */
export function PrivacyPage() {
  return (
    <main className="stack narrow">
      <PageTitle title={t('سياسة الخصوصية')} />
      <h1 className="page-title">{t('سياسة الخصوصية')}</h1>
      <p className="pmeta">{t('آخر تحديث')}: {formatDate(POLICY_UPDATED)}</p>
      {privacyPolicy(language === 'en' ? 'en' : 'ar').map((s) => <Section key={s.title || 'intro'} section={s} />)}
      <section className="tile">
        <h2>{t('10. التواصل')}</h2>
        <p className="prose">
          {t('البريد الإلكتروني')}: <a className="auth-link" href={`mailto:${POLICY_EMAIL}`} dir="ltr">{POLICY_EMAIL}</a>
        </p>
        <p className="prose">
          {t('واتساب')}: <a className="auth-link" href="https://wa.me/249118424422" target="_blank" rel="noopener noreferrer" dir="ltr">+249118424422</a>
        </p>
        <div className="how-actions"><Link to="/delete-account" className="btn-line">{t('حذف الحساب')}</Link></div>
      </section>
    </main>
  );
}
