import { useState, type FormEvent } from 'react';
import { authErrorText, noticeText, useAuth, type AccessNotice } from '../auth/AuthProvider';
import { t } from '../i18n';
import { Icon } from '../ui/Icon';

export default function LoginPage({ notice }: { notice: AccessNotice | null }) {
  const { signIn, resetPassword } = useAuth();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [show, setShow] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [info, setInfo] = useState<string | null>(null);

  const submit = async (e: FormEvent) => {
    e.preventDefault();
    setError(null);
    setInfo(null);
    if (!email.trim() || !password) {
      setError(t('اكتب البريد الإلكتروني وكلمة المرور.'));
      return;
    }
    setBusy(true);
    try {
      await signIn(email, password);
    } catch (err) {
      setError(authErrorText(err));
      setBusy(false);
    }
  };

  const forgot = async () => {
    setError(null);
    setInfo(null);
    if (!email.trim()) {
      setError(t('اكتب بريدك الإلكتروني أولًا، ثم اضغط «نسيت كلمة المرور؟».'));
      return;
    }
    try {
      await resetPassword(email);
      setInfo(t('إن كان البريد مسجّلًا فستصلك رسالة لتعيين كلمة مرور جديدة.'));
    } catch (err) {
      setError(authErrorText(err));
    }
  };

  const shown = error ?? (notice ? noticeText(notice) : null);

  return (
    <div className="signin">
      <form className="card signin-card" onSubmit={submit} noValidate>
        <div className="signin-head">
          <span className="signin-logo"><img src="/icon-192.png" alt={t('سوق السودان للتقنية')} /></span>
          <div>
            <h1>{t('بوابة الفني')}</h1>
            <p>{t('مهام التركيب من شركتك، في موبايلك')}</p>
          </div>
        </div>
        {shown && (
          <p className="signin-err" role="alert">
            {shown}
          </p>
        )}
        {info && (
          <p className="strip ok" role="status">
            {info}
          </p>
        )}
        <div className="fld">
          <label htmlFor="login-email">{t('البريد الإلكتروني')}</label>
          <div className="box">
            <input id="login-email" type="email" dir="ltr" inputMode="email" autoComplete="username" value={email} onChange={(e) => setEmail(e.target.value)} />
          </div>
        </div>
        <div className="fld">
          <label htmlFor="login-pass">{t('كلمة المرور')}</label>
          <div className="box">
            <input id="login-pass" type={show ? 'text' : 'password'} dir="ltr" autoComplete="current-password" value={password} onChange={(e) => setPassword(e.target.value)} />
            <button type="button" className="eye" aria-pressed={show} aria-label={show ? t('إخفاء كلمة المرور') : t('إظهار كلمة المرور')} onClick={() => setShow(!show)}>
              <Icon name="eye" />
            </button>
          </div>
        </div>
        <button className="btn big" type="submit" disabled={busy}>
          {busy ? t('جارٍ الدخول…') : t('دخول')}
        </button>
        <button type="button" className="signin-link" onClick={forgot}>
          {t('نسيت كلمة المرور؟')}
        </button>
        <div className="signin-alt">
          <p>{t('حسابك تنشئه شركتك. في أول دخول استخدم كلمة المرور المؤقتة التي أرسلتها الشركة، ثم اختر كلمة جديدة.')}</p>
          <p>
            {t('لست فنيًا؟')}{' '}
            <a href="https://sictm.net">{t('تسوّق في sictm.net')}</a>
          </p>
        </div>
      </form>
    </div>
  );
}
