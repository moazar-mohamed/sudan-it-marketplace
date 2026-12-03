import { Link, useSearchParams } from 'react-router-dom';
import { GUIDE_STATE } from '../components/FirstVisitGuide';
import { HowSteps } from '../components/HowItWorks';
import { PageTitle } from '../components/PageTitle';
import { companySteps, customerQuestions, customerSteps } from '../data/howItWorks';
import { t } from '../i18n';

/** «كيف يعمل الموقع»: buying on the site (for customers) and selling on it (for companies). */
export function HowItWorksPage() {
  const [params, setParams] = useSearchParams();
  const forCompanies = params.get('for') === 'companies';
  const show = (companies: boolean) => setParams(companies ? { for: 'companies' } : {}, { replace: true });

  return (
    <main className="stack narrow how-page">
      <PageTitle title={t('كيف يعمل الموقع')} />
      <h1 className="page-title">{t('كيف يعمل الموقع')}</h1>
      <p className="pmeta">{t('سوق السودان للتقنية يجمع الشركات التقنية في مكان واحد: تختار وتطلب من الشركة مباشرة، وتدفع لها بالتحويل البنكي.')}</p>

      <div className="how-tabs" role="tablist" aria-label={t('كيف يعمل الموقع')}>
        <button type="button" role="tab" aria-selected={!forCompanies} className={!forCompanies ? 'on' : ''} onClick={() => show(false)}>
          {t('للعملاء')}
        </button>
        <button type="button" role="tab" aria-selected={forCompanies} className={forCompanies ? 'on' : ''} onClick={() => show(true)}>
          {t('للشركات')}
        </button>
      </div>

      {forCompanies ? (
        <>
          <section className="tile">
            <h2>{t('بيع منتجاتك وخدماتك على المنصة')}</h2>
            <HowSteps steps={companySteps()} />
          </section>
          <div className="how-actions">
            <Link to="/join-company" className="btn-solid">{t('سجّل شركتك')}</Link>
            <a href="https://company.sictm.net" className="btn-line" target="_blank" rel="noopener noreferrer">{t('لديك حساب؟ لوحة الشركة')}</a>
          </div>
        </>
      ) : (
        <>
          <section className="tile">
            <h2>{t('اطلب في أربع خطوات')}</h2>
            <HowSteps steps={customerSteps()} />
          </section>
          <section className="tile how-faq">
            <h2>{t('أسئلة شائعة')}</h2>
            {customerQuestions().map((q) => (
              <details key={q.title}>
                <summary>{q.title}</summary>
                <p>{q.text}</p>
                {q.link && <Link to={q.link.to} className="auth-link">{q.link.label}</Link>}
              </details>
            ))}
          </section>
          <div className="how-actions">
            <Link to="/browse" className="btn-solid">{t('ابدأ التسوق')}</Link>
            <Link to="/" state={GUIDE_STATE} className="btn-line">{t('شغّل الإرشادات')}</Link>
          </div>
        </>
      )}
    </main>
  );
}
