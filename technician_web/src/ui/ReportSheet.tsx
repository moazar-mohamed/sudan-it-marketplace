import { useState } from 'react';
import { useProfile } from '../auth/AuthProvider';
import { CHAT_REPORT_REASONS, ReportLimitReached, reportCustomerMessage } from '../data/chatReport';
import type { ChatMessage } from '../data/types';
import { t } from '../i18n';
import { Sheet } from './kit';
import { useToast } from './toast';

/** Reports a customer's message to the platform team: a reason and a note. */
export function ReportSheet({ orderId, customerName, message, onClose }: { orderId: string; customerName: string; message: ChatMessage; onClose: () => void }) {
  const profile = useProfile();
  const toast = useToast();
  const [reason, setReason] = useState<string>(CHAT_REPORT_REASONS[0].value);
  const [note, setNote] = useState('');
  const [busy, setBusy] = useState(false);

  const send = async () => {
    setBusy(true);
    try {
      await reportCustomerMessage(profile, orderId, customerName, message, reason, note);
      toast(t('تم إرسال البلاغ إلى إدارة المنصة.'));
      onClose();
    } catch (e) {
      toast(e instanceof ReportLimitReached ? t('وصلت إلى حد البلاغات اليومي (5). حاول غدًا.') : t('تعذّر إرسال البلاغ.'), 'err');
      setBusy(false);
    }
  };

  return (
    <Sheet title={t('الإبلاغ عن رسالة')} onClose={onClose}>
      {(titleId) => (
        <>
          <h2 id={titleId} style={{ fontSize: 18 }}>{t('الإبلاغ عن رسالة')}</h2>
          <p className="lbl" style={{ overflowWrap: 'anywhere' }}>{message.text.length > 140 ? `${message.text.slice(0, 140)}…` : message.text}</p>
          <div role="radiogroup" aria-label={t('السبب')} style={{ display: 'flex', flexWrap: 'wrap', gap: 8 }}>
            {CHAT_REPORT_REASONS.map((r) => (
              <button
                key={r.value}
                type="button"
                role="radio"
                aria-checked={reason === r.value}
                className="chip"
                style={reason === r.value ? { background: 'var(--action)', borderColor: 'var(--action)', color: '#fff' } : undefined}
                onClick={() => setReason(r.value)}
              >
                {r.label}
              </button>
            ))}
          </div>
          <textarea
            rows={3}
            maxLength={2000}
            placeholder={t('ملاحظة (اختياري)')}
            aria-label={t('ملاحظة')}
            value={note}
            onChange={(e) => setNote(e.target.value)}
            style={{ width: '100%', border: '1px solid var(--line)', background: 'var(--surface-2)', color: 'var(--text)', borderRadius: 14, padding: 12, font: 'inherit', resize: 'vertical' }}
          />
          <button type="button" className="btn" disabled={busy} onClick={() => void send()}>{t('إرسال البلاغ')}</button>
        </>
      )}
    </Sheet>
  );
}
