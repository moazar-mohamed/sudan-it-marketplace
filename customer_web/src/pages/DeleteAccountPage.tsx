import { useState } from 'react';
import type { FormEvent } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { useAuth } from '../auth';
import { BusyLabel } from '../components/BusyLabel';
import { PageTitle } from '../components/PageTitle';
import { hasPassword } from '../data/account';
import { useCatalog } from '../data/DataProvider';
import { deleteMyAccount } from '../data/deleteAccount';
import { loginPath } from '../data/nextPath';
import { t } from '../i18n';

/** What goes at once and what stays for 90 days. The app says the same. */
export function WhatIsDeleted() {
  return (
    <>
      <section className="tile">
        <h2>{t('يُحذف فورًا')}</h2>
        <ul className="delete-list">
          <li>{t('حسابك وبريدك وبيانات ملفك')}</li>
          <li>{t('المفضلة والإشعارات')}</li>
          <li>{t('اسمك من تقييماتك (يبقى التقييم بدون اسم)')}</li>
        </ul>
      </section>
      <section className="tile">
        <h2>{t('يُحذف بعد 90 يومًا')}</h2>
        <ul className="delete-list">
          <li>{t('اسمك ورقمك وعنوانك في الطلبات السابقة')}</li>
          <li>{t('صور الإيصالات')}</li>
          <li>{t('المحادثات والبلاغات وسجل الاستخدام')}</li>
        </ul>
        <p className="pmeta">{t('نحتفظ بها هذه المدة لمتابعة الضمان ومنع الاحتيال.')}</p>
      </section>
      <section className="tile">
        <h2>{t('يبقى في سجل الشركة')}</h2>
        <p className="prose" style={{ margin: 0 }}>{t('رقم الطلب والمنتج والسعر والتاريخ، بدون اسمك.')}</p>
      </section>
    </>
  );
}

function DeleteForm() {
  const { user } = useAuth();
  const [password, setPassword] = useState('');
  const [sure, setSure] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  if (!user) return null;
  const withPassword = hasPassword(user);

  async function submit(e: FormEvent) {
    e.preventDefault();
    if (withPassword && password === '') return setError(t('أدخل كلمة المرور الحالية.'));
    setBusy(true);
    setError('');
    const problem = await deleteMyAccount(user!, password);
    if (problem === null) return; // the page is leaving
    setBusy(false);
    setError(problem);
  }

  return (
    <form className="tile" onSubmit={submit} noValidate>
      <h2>{t('تأكيد الحذف')}</h2>
      <p className="prose" style={{ margin: 0 }}>{t('لا يمكن التراجع عن الحذف. إن أنشأت حسابًا جديدًا فلن تعود طلباتك السابقة.')}</p>
      {withPassword && (
        <label className="field">
          {t('كلمة المرور الحالية')}
          <input type="password" autoComplete="current-password" value={password} onChange={(e) => setPassword(e.target.value)} disabled={busy} dir="ltr" />
        </label>
      )}
      <label className="check">
        <input type="checkbox" checked={sure} onChange={(e) => setSure(e.target.checked)} disabled={busy} />
        <span>{t('أفهم أن حسابي سيُحذف نهائيًا')}</span>
      </label>
      {error && <div className="error" role="alert">{error}</div>}
      <button className="btn btn-danger" type="submit" disabled={busy || !sure} aria-busy={busy}>
        <BusyLabel busy={busy} busyText={t('جارٍ الحذف…')}>{withPassword ? t('حذف حسابي نهائيًا') : t('تأكيد بحساب Google والحذف')}</BusyLabel>
      </button>
    </form>
  );
}

/** Open to everyone (Google Play asks for this address): how an account is deleted, and the deletion itself. */
export function DeleteAccountPage() {
  const { profile } = useCatalog();
  const [params] = useSearchParams();

  if (params.get('done') && !profile) {
    return (
      <main className="stack narrow">
        <PageTitle title={t('تم حذف حسابك')} />
        <h1 className="page-title">{t('تم حذف حسابك')}</h1>
        <div className="ok-note" role="status">{t('حُذف حسابك. يمكنك متابعة التصفّح كزائر.')}</div>
        <div className="how-actions"><Link to="/" className="btn-solid">{t('الرئيسية')}</Link></div>
      </main>
    );
  }

  return (
    <main className="stack narrow">
      <PageTitle title={t('حذف الحساب')} />
      <h1 className="page-title">{t('حذف الحساب')}</h1>
      <p className="pmeta">{t('من حسابك في الموقع أو التطبيق: افتح «حسابي» ثم «حذف حسابي». لا يمكن الحذف وعندك طلب لم يكتمل.')}</p>
      <WhatIsDeleted />
      {profile ? (
        <DeleteForm />
      ) : (
        <section className="tile">
          <p className="prose" style={{ margin: 0 }}>{t('سجّل الدخول لحذف حسابك. إن لم تستطع الدخول فراسلنا على واتساب من الرقم المسجّل في حسابك.')}</p>
          <div className="how-actions" style={{ marginTop: 14 }}>
            <Link to={loginPath('/delete-account')} className="btn-solid">{t('تسجيل الدخول')}</Link>
            <a href="https://wa.me/249118424422" className="btn-line" target="_blank" rel="noopener noreferrer">{t('واتساب')}</a>
          </div>
        </section>
      )}
    </main>
  );
}
