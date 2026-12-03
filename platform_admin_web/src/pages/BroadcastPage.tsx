import { useState } from 'react';
import { Link } from 'react-router-dom';
import { useAuth } from '../auth/AuthProvider';
import { useConfirm, useRunner } from '../components/feedback';
import { Card, PageHeader } from '../components/ui';
import {
  BROADCAST_AUDIENCES,
  EMPTY_BROADCAST,
  MAX_BROADCAST_BODY,
  MAX_BROADCAST_TITLE,
  broadcastProblem,
  sendBroadcast,
  useBroadcasts,
  type BroadcastDraft,
} from '../data/broadcasts';
import { useI18n } from '../i18n/I18nProvider';

/** How the push will look on a phone, in each language (English falls back to the Arabic, as the relay sends it). */
function BroadcastPreview({ draft }: { draft: BroadcastDraft }) {
  const { t } = useI18n();
  const english = draft.titleEn.trim() && draft.bodyEn.trim();
  const langs = [
    { lang: 'ar', title: draft.titleAr, body: draft.bodyAr, app: 'سوق السودان للتقنية', now: 'الآن' },
    { lang: 'en', title: english ? draft.titleEn : draft.titleAr, body: english ? draft.bodyEn : draft.bodyAr, app: 'Sudan ICT Marketplace', now: 'now' },
  ];
  return (
    <div className="previews" aria-label={t('broadcast.preview')}>
      {langs.map((p) => (
        <div key={p.lang} className="phone" dir={p.lang === 'ar' ? 'rtl' : 'ltr'} lang={p.lang}>
          <span className="phone__lang">{p.lang === 'ar' ? 'العربية' : 'English'}</span>
          {p.title.trim() ? (
            <div className="push-preview">
              <span className="push-preview__app">
                <img src="/icon-192.png" alt="" width={18} height={18} /> {p.app} · {p.now}
              </span>
              <strong>{p.title.trim()}</strong>
              <span>{p.body.trim()}</span>
            </div>
          ) : (
            <p className="muted preview__empty">{t('broadcast.preview.empty')}</p>
          )}
        </div>
      ))}
    </div>
  );
}

/** Platform Admin sends a push to every customer, every company, or both, and sees what was sent before. */
export function BroadcastPage() {
  const { t, dateTime } = useI18n();
  const { state } = useAuth();
  const { busy, run } = useRunner();
  const confirm = useConfirm();
  const history = useBroadcasts();
  const [draft, setDraft] = useState<BroadcastDraft>(EMPTY_BROADCAST);
  const [tried, setTried] = useState(false);
  const problem = broadcastProblem(draft);
  const senderName = state.status === 'authorized' ? state.profile.fullName || state.profile.email : '';

  const send = async () => {
    setTried(true);
    if (problem) return;
    const ok = await confirm({
      title: t('broadcast.confirm.title'),
      body: t('broadcast.confirm.body', { audience: t(`broadcast.audience.${draft.audience}`) }),
      confirmLabel: t('broadcast.send'),
    });
    if (!ok) return;
    const done = await run('send', () => sendBroadcast(draft, senderName), (result) =>
      result.pushed ? t('broadcast.sent') : t('broadcast.savedNotPushed'),
    );
    if (done) {
      setDraft(EMPTY_BROADCAST);
      setTried(false);
    }
  };

  const field = (key: keyof BroadcastDraft, label: string, max: number, dir: 'rtl' | 'ltr', rows = 0) => {
    const value = draft[key];
    const over = value.trim().length > max;
    return (
      <label className="field">
        <span>{label}</span>
        {rows ? (
          <textarea dir={dir} rows={rows} value={value} onChange={(e) => setDraft({ ...draft, [key]: e.target.value })} />
        ) : (
          <input dir={dir} value={value} onChange={(e) => setDraft({ ...draft, [key]: e.target.value })} />
        )}
        <small className={over ? 'field__error' : 'muted'}>
          {value.trim().length}/{max}
        </small>
      </label>
    );
  };

  return (
    <>
      <PageHeader title={t('broadcast.title')} subtitle={t('broadcast.subtitle')} />
      <Card title={t('broadcast.new')}>
        <label className="field">
          <span>{t('broadcast.audience')}</span>
          <select className="select" value={draft.audience} onChange={(e) => setDraft({ ...draft, audience: e.target.value as BroadcastDraft['audience'] })}>
            {BROADCAST_AUDIENCES.map((a) => (
              <option key={a} value={a}>
                {t(`broadcast.audience.${a}`)}
              </option>
            ))}
          </select>
        </label>
        {field('titleAr', t('broadcast.titleAr'), MAX_BROADCAST_TITLE, 'rtl')}
        {field('bodyAr', t('broadcast.bodyAr'), MAX_BROADCAST_BODY, 'rtl', 3)}
        {field('titleEn', t('broadcast.titleEn'), MAX_BROADCAST_TITLE, 'ltr')}
        {field('bodyEn', t('broadcast.bodyEn'), MAX_BROADCAST_BODY, 'ltr', 3)}
        <label className="field">
          <span>{t('broadcast.link')}</span>
          <input dir="ltr" placeholder="https://sictm.net/..." value={draft.linkUrl} onChange={(e) => setDraft({ ...draft, linkUrl: e.target.value })} />
          <small className="muted">{t('broadcast.linkHint')}</small>
        </label>
        <h3 className="preview-title">{t('broadcast.preview')}</h3>
        <BroadcastPreview draft={draft} />
        {tried && problem && (
          <p className="field__error" role="alert">
            {t(problem)}
          </p>
        )}
        <p className="muted">{t('broadcast.note')}</p>
        <p className="muted">
          {t('broadcast.bannerHint')} <Link to="/settings">{t('nav.settings')}</Link>
        </p>
        <button className="btn btn--primary" disabled={busy === 'send'} onClick={send}>
          {busy === 'send' ? t('broadcast.sending') : t('broadcast.send')}
        </button>
      </Card>
      <Card title={t('broadcast.history')}>
        {history.status === 'error' ? (
          <p className="field__error" role="alert">{t('broadcast.loadFailed')}</p>
        ) : history.status === 'loading' ? (
          <p className="muted">{t('common.loading')}</p>
        ) : history.items.length === 0 ? (
          <p className="muted" role="status">{t('broadcast.none')}</p>
        ) : (
          <ul className="broadcast-list">
            {history.items.map((b) => (
              <li key={b.id}>
                <div className="broadcast-list__top">
                  <strong>{b.titleAr}</strong>
                  <span className={b.sentAt ? 'badge badge--success' : 'badge badge--warning'}>
                    {b.sentAt ? t('broadcast.status.sent') : t('broadcast.status.notSent')}
                  </span>
                </div>
                <p>{b.bodyAr}</p>
                <small className="muted">
                  {t(`broadcast.audience.${b.audience}`)} · {b.senderName} · {b.createdAt ? dateTime(b.createdAt) : ''}
                  {b.linkUrl && (
                    <>
                      {' · '}
                      <a href={b.linkUrl} target="_blank" rel="noopener noreferrer" dir="ltr">
                        {b.linkUrl}
                      </a>
                    </>
                  )}
                </small>
              </li>
            ))}
          </ul>
        )}
      </Card>
    </>
  );
}
