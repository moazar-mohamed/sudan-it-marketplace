import { useEffect, useState } from 'react';
import { Link, Navigate } from 'react-router-dom';
import { doc, updateDoc } from 'firebase/firestore';
import { db } from '../firebase';
import { syncCityTopic, turnPushOff, turnPushOn, usePushState } from '../data/webPush';
import type { PushState } from '../data/webPush';
import type { UserProfile } from '../data/types';
import { t } from '../i18n';
import { BusyLabel } from './BusyLabel';
import { Icon, PATHS } from './Icon';
import { PageTitle } from './PageTitle';

/** The kinds a customer can switch off, in three groups; the same keys and groups as the app's Settings. */
const GROUPS = [
  {
    id: 'orders',
    icon: PATHS.box,
    label: t('طلباتك'),
    kinds: [
      { key: 'orders', label: t('الطلبات والدفع والتقييمات'), hint: t('تأكيد الدفع والتوصيل وتذكير التقييم') },
      { key: 'serviceRequests', label: t('طلبات الخدمات'), hint: t('رد الشركة وتقدّم الخدمة') },
    ],
  },
  {
    id: 'messages',
    icon: PATHS.chat,
    label: t('الرسائل والردود'),
    kinds: [
      { key: 'chat', label: t('رسائل المحادثات'), hint: t('رسائل الشركات والفنيين') },
      { key: 'reports', label: t('ردود البلاغات'), hint: t('الردود على البلاغات التي أرسلتها') },
    ],
  },
  {
    id: 'news',
    icon: PATHS.bell,
    label: t('أخبار وعروض'),
    kinds: [
      { key: 'cityAnnouncements', label: t('شركات جديدة في مدينتك'), hint: t('عندما تبدأ شركة بخدمة مدينتك') },
      { key: 'announcements', label: t('عروض وأخبار المنصة'), hint: t('ما ترسله إدارة المنصة') },
    ],
  },
];

function stateText(state: PushState): string {
  switch (state) {
    case 'on':
      return t('الإشعارات مفعّلة على هذا المتصفح، وتصلك حتى والموقع مغلق.');
    case 'blocked':
      return t('الإشعارات محظورة في هذا المتصفح. اسمح بها من رمز القفل بجانب عنوان الموقع، ثم ارجع إلى هنا.');
    case 'unsupported':
      return t('هذا المتصفح لا يدعم الإشعارات.');
    case 'homeScreen':
      return t('على الآيفون: اضغط زر المشاركة ثم «إضافة إلى الشاشة الرئيسية»، وافتح الموقع من الأيقونة الجديدة، ثم فعّل الإشعارات من هنا.');
    default:
      return t('فعّل الإشعارات لتعرف بتحديثات طلباتك ورسائل الشركات حتى والموقع مغلق.');
  }
}

/** Turns pushes on or off for this browser. */
function usePushSwitch(uid: string) {
  const [state, setState] = usePushState();
  const [busy, setBusy] = useState(false);
  const [failed, setFailed] = useState(false);
  const change = async (on: boolean) => {
    setBusy(true);
    setFailed(false);
    try {
      if (on) {
        const next = await turnPushOn(uid);
        setState(next);
        if (next === 'on') void syncCityTopic();
      } else {
        await turnPushOff(uid);
        setState('off');
      }
    } catch {
      setFailed(true);
    } finally {
      setBusy(false);
    }
  };
  return { state, busy, failed, change };
}

const ChangeFailed = () => <p className="error" role="alert">{t('تعذّر تغيير الإشعارات. تحقق من اتصالك وحاول مرة أخرى.')}</p>;

/** The invitation on the notifications page, while this browser's pushes are off. */
export function PushInvite({ profile }: { profile: UserProfile }) {
  const { state, busy, failed, change } = usePushSwitch(profile.id);
  if (state !== 'off' && state !== 'homeScreen') return null;
  return (
    <div className="tile push-invite">
      <p className="pmeta">{stateText(state)}</p>
      {state === 'off' && (
        <button className="btn" type="button" disabled={busy} aria-busy={busy} onClick={() => void change(true)}>
          <BusyLabel busy={busy} busyText={t('جارٍ التفعيل…')}>{t('تفعيل الإشعارات على هذا المتصفح')}</BusyLabel>
        </button>
      )}
      {failed && <ChangeFailed />}
    </div>
  );
}

function SwitchRow({ icon, label, hint, on, disabled, onChange }: { icon?: string; label: string; hint: string; on: boolean; disabled?: boolean; onChange: (on: boolean) => void }) {
  return (
    <label className="row push-row">
      {icon && <span className="push-ico"><Icon d={icon} size={20} /></span>}
      <span className="grow">
        <strong>{label}</strong>
        <span className="pmeta">{hint}</span>
      </span>
      <input type="checkbox" role="switch" className="switch" checked={on} disabled={disabled} onChange={(e) => onChange(e.target.checked)} />
    </label>
  );
}

/** This browser's switch, then the three groups; each opens its own page (`?notifications=`). */
export function PushSettings({ profile }: { profile: UserProfile }) {
  const { state, busy, failed, change } = usePushSwitch(profile.id);
  const prefs = profile.pushPrefs ?? {};
  const isOn = (key: string) => prefs[key] !== false;

  return (
    <>
      <h2 className="group-title">{t('الإشعارات')}</h2>
      <section className="rows" aria-label={t('إشعارات هذا الجهاز')}>
        <SwitchRow
          icon={PATHS.bell}
          label={t('إشعارات هذا الجهاز')}
          hint={busy ? t('جارٍ الحفظ…') : stateText(state ?? 'off')}
          on={state === 'on'}
          disabled={busy || (state !== 'on' && state !== 'off')}
          onChange={(on) => void change(on)}
        />
      </section>
      {failed && <ChangeFailed />}
      <section className="rows" aria-label={t('الإشعارات')}>
        {GROUPS.map((group) => (
          <Link key={group.id} className="row push-row" to={`/settings?notifications=${group.id}`}>
            <span className="push-ico"><Icon d={group.icon} size={20} /></span>
            <span className="grow">
              <strong>{group.label}</strong>
              <span className="pmeta">{t('مفعّل {0} من {1}', group.kinds.filter((k) => isOn(k.key)).length, group.kinds.length)}</span>
            </span>
            <Icon d={PATHS.chevron} size={18} />
          </Link>
        ))}
      </section>
    </>
  );
}

/** One group's page: a switch for each kind. Null for an unknown group. */
export function PushGroupPage({ profile, group: id }: { profile: UserProfile; group: string }) {
  const group = GROUPS.find((g) => g.id === id);
  const [prefs, setPrefs] = useState<Record<string, boolean>>(profile.pushPrefs ?? {});
  const [saveFailed, setSaveFailed] = useState(false);
  // The address keeps its path (/settings), so the page starts at its top by itself.
  useEffect(() => window.scrollTo(0, 0), []);
  if (!group) return <Navigate to="/settings" replace />;

  const toggle = async (key: string, on: boolean) => {
    const before = prefs;
    const next = { ...prefs, [key]: on };
    setPrefs(next);
    setSaveFailed(false);
    try {
      await updateDoc(doc(db, 'users', profile.id), { pushPrefs: next });
    } catch {
      setPrefs(before);
      setSaveFailed(true);
    }
  };

  return (
    <main className="stack narrow">
      <PageTitle title={group.label} />
      <Link to="/settings" className="auth-link push-back">{t('العودة إلى الإعدادات')}</Link>
      <h1 className="page-title">{group.label}</h1>
      <section className="rows" aria-label={group.label}>
        {group.kinds.map((kind) => (
          <SwitchRow key={kind.key} label={kind.label} hint={kind.hint} on={prefs[kind.key] !== false} onChange={(on) => void toggle(kind.key, on)} />
        ))}
      </section>
      <p className="pmeta">{t('اختيارك يسري على الموبايل والمتصفح. تبقى كل الإشعارات ظاهرة داخل صفحة الإشعارات.')}</p>
      {saveFailed && <p className="error" role="alert">{t('تعذّر حفظ الاختيار. حاول مرة أخرى.')}</p>}
    </main>
  );
}
