import { useEffect, useState } from 'react';
import { loadReceipt } from '../data/orders';
import { t } from '../i18n';
import { BusyLabel } from './BusyLabel';

/** Read on demand: every read spends part of the free daily quota, so a failure is retried by hand. */
export function ReceiptButton({ orderId, collection = 'order_receipts' }: { orderId: string; collection?: 'order_receipts' | 'service_receipts' }) {
  const [url, setUrl] = useState('');
  const [state, setState] = useState<'idle' | 'loading' | 'none' | 'failed'>('idle');
  useEffect(() => () => {
    if (url) URL.revokeObjectURL(url);
  }, [url]);

  async function open() {
    setState('loading');
    try {
      const blob = await loadReceipt(orderId, collection);
      if (blob) {
        setUrl(URL.createObjectURL(blob));
        setState('idle');
      } else setState('none');
    } catch {
      setState('failed');
    }
  }

  return (
    <>
      <button className="mini-btn" disabled={state === 'loading'} aria-busy={state === 'loading'} onClick={open}><BusyLabel busy={state === 'loading'} busyText={t('جارٍ تحميل الإيصال…')}>{t('عرض الإيصال')}</BusyLabel></button>
      {state === 'none' && <span className="pmeta">{t('لا توجد صورة إيصال لهذا الطلب.')}</span>}
      {state === 'failed' && <span className="error" style={{ marginTop: 0 }}>{t('تعذّر تحميل الإيصال. تحقق من اتصالك وحاول مرة أخرى.')}</span>}
      {url && (
        <div className="scrim" onMouseDown={() => setUrl('')}>
          <div className="palette receipt-panel" role="dialog" aria-modal="true" aria-label={t('إيصال الدفع')} onMouseDown={(e) => e.stopPropagation()}>
            <h2>{t('إيصال الدفع')}</h2>
            <img src={url} alt={t('إيصال الدفع')} />
            <button className="btn ghost" onClick={() => setUrl('')}>{t('إغلاق')}</button>
          </div>
        </div>
      )}
    </>
  );
}
