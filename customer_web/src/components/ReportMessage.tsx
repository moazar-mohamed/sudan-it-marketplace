import { useState } from 'react';
import { Link } from 'react-router-dom';
import { replyExcerpt } from '../data/chats';
import { useAccount } from '../data/DataProvider';
import { CHAT_REPORT_REASONS, DETAILS_MAX, ReportLimitReached, submitReport } from '../data/reports';
import { t } from '../i18n';
import { BusyLabel } from './BusyLabel';

/**
 * Reports the other side's message to the platform team: a reason and a note.
 * The report carries the message's text as it is now; the sender follows it in
 * «بلاغاتي».
 */
export function ReportMessage({
  chatId,
  otherName,
  message,
  onClose,
}: {
  chatId: string;
  otherName: string;
  message: { id: string; text: string; senderRole: 'customer' | 'company' | 'technician' };
  onClose: () => void;
}) {
  const profile = useAccount();
  const [reason, setReason] = useState<string>(CHAT_REPORT_REASONS[0].value);
  const [note, setNote] = useState('');
  const [state, setState] = useState<'idle' | 'sending' | 'sent'>('idle');
  const [error, setError] = useState('');

  async function send() {
    setState('sending');
    setError('');
    try {
      await submitReport(profile, {
        reason,
        subject: t('بلاغ عن رسالة في محادثة مع {0}', otherName).slice(0, 120),
        details: note.trim() || t('بلاغ عن رسالة'),
        orderRef: '',
        chatRef: { chatId, messageId: message.id, text: message.text, senderRole: message.senderRole },
      });
      setState('sent');
    } catch (e) {
      setState('idle');
      setError(e instanceof ReportLimitReached ? t('وصلت إلى حد البلاغات اليومي (5). حاول غدًا.') : t('تعذّر إرسال البلاغ. يرجى المحاولة مرة أخرى.'));
    }
  }

  return (
    <div className="img-view report-sheet" role="dialog" aria-label={t('الإبلاغ عن رسالة')} onClick={onClose}>
      <div className="tile report-box" onClick={(e) => e.stopPropagation()}>
        {state === 'sent' ? (
          <>
            <h2>{t('تم إرسال البلاغ')}</h2>
            <p className="prose">{t('ستراجعه إدارة المنصة. تابع حالته في «بلاغاتي».')}</p>
            <div className="report-actions">
              <Link to="/reports" className="btn-line">{t('بلاغاتي')}</Link>
              <button type="button" className="btn-solid" onClick={onClose}>{t('تم')}</button>
            </div>
          </>
        ) : (
          <>
            <h2>{t('الإبلاغ عن رسالة')}</h2>
            <p className="report-quote">{replyExcerpt(message.text)}</p>
            <div className="chips" role="radiogroup" aria-label={t('السبب')}>
              {CHAT_REPORT_REASONS.map((r) => (
                <label key={r.value} className={`chip-link${reason === r.value ? ' on' : ''}`}>
                  <input className="sr-only" type="radio" name="report-reason" checked={reason === r.value} onChange={() => setReason(r.value)} />
                  {r.label}
                </label>
              ))}
            </div>
            <textarea rows={3} maxLength={DETAILS_MAX} placeholder={t('ملاحظة (اختياري)')} aria-label={t('ملاحظة')} value={note} onChange={(e) => setNote(e.target.value)} />
            {error && <div className="error" role="alert">{error}</div>}
            <div className="report-actions">
              <button type="button" className="btn-line" onClick={onClose}>{t('إلغاء')}</button>
              <button type="button" className="btn-solid" disabled={state === 'sending'} aria-busy={state === 'sending'} onClick={send}>
                <BusyLabel busy={state === 'sending'}>{t('إرسال البلاغ')}</BusyLabel>
              </button>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
