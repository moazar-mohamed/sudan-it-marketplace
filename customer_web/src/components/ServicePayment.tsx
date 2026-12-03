import { useEffect, useMemo, useRef, useState } from 'react';
import type { ChangeEvent } from 'react';
import { useAccount } from '../data/DataProvider';
import { formatPrice } from '../data/format';
import { usePaymentAccounts } from '../data/hooks';
import { prepareReceipt, ReceiptProblem } from '../data/receiptImage';
import { canPay, payRequest, RequestRefused } from '../data/serviceRequests';
import type { ReceiptImage, ServiceRequest } from '../data/types';
import { t } from '../i18n';
import { AccountCard } from './AccountCard';
import { ReceiptButton } from './ReceiptButton';
import { Skeleton } from './Bits';

/** A service request's payment: what it waits for, and the receipt form when it is the customer's turn. */
export function ServicePayment({ request }: { request: ServiceRequest }) {
  if (canPay(request)) return <PayForm request={request} />;
  if (request.status === 'cancelled' || request.status === 'rejected') return null;
  const text =
    request.paymentStatus === 'confirmed' ? t('أكدت الشركة دفعك.')
    : request.paymentStatus === 'submitted' ? t('وصل إيصالك، وتراجعه الشركة الآن.')
    : t('تدفع هنا بعد إكمال العمل.');
  return (
    <section className="tile">
      <div className="tile-head">
        <h2>{t('الدفع')}</h2>
        {request.paymentStatus === 'confirmed' && <span className="status ok">{t('مؤكد')}</span>}
        {request.paymentStatus === 'submitted' && <span className="status warn">{t('بانتظار التأكيد')}</span>}
      </div>
      <p className="prose">{text}</p>
      {request.paymentStatus !== 'none' && <ReceiptButton orderId={request.id} collection="service_receipts" />}
    </section>
  );
}

function PayForm({ request }: { request: ServiceRequest }) {
  const profile = useAccount();
  const fileInput = useRef<HTMLInputElement>(null);
  const { accounts, failed } = usePaymentAccounts(request.companyId);
  const [receipt, setReceipt] = useState<ReceiptImage | null>(null);
  const [busy, setBusy] = useState<'' | 'preparing' | 'sending'>('');
  const [error, setError] = useState('');
  const preview = useMemo(
    () => (receipt ? URL.createObjectURL(new Blob([new Uint8Array(receipt.bytes)], { type: 'image/jpeg' })) : ''),
    [receipt],
  );
  useEffect(() => () => {
    if (preview) URL.revokeObjectURL(preview);
  }, [preview]);

  async function pick(e: ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0];
    e.target.value = '';
    if (!file) return;
    setBusy('preparing');
    setError('');
    try {
      setReceipt(await prepareReceipt(file));
    } catch (err) {
      setError(err instanceof ReceiptProblem ? err.message : t('تعذّرت قراءة هذا الملف كصورة. اختر صورة أو لقطة شاشة للإيصال.'));
    } finally {
      setBusy('');
    }
  }

  async function submit() {
    if (!receipt) return setError(t('يرجى رفع صورة إيصال التحويل أو اختيارها قبل الإرسال.'));
    setBusy('sending');
    setError('');
    try {
      await payRequest(request, profile.id, receipt);
    } catch (err) {
      setError(err instanceof RequestRefused ? err.message : t('تعذر إرسال الإيصال. يرجى المحاولة مرة أخرى.'));
      setBusy('');
    }
  }

  return (
    <section className="tile" aria-label={t('الدفع')}>
      <h2>{t('ادفع للشركة')}</h2>
      {request.paymentStatus === 'rejected' && <div className="error" role="alert">{t('لم تستطع الشركة تأكيد إيصالك. راجع التحويل وأرسل إيصالًا جديدًا.')}</div>}
      <p className="prose">{t('حوّل المبلغ إلى أحد حسابات الشركة، ثم ارفع صورة الإيصال.')}</p>
      <p><span className="pmeta">{t('المبلغ المطلوب تحويله')}</span> <strong className="price">{formatPrice(request.agreedPrice!)}</strong></p>
      {accounts === null ? (
        <Skeleton height={120} />
      ) : failed ? (
        <div className="error" role="alert">{t('تعذّر تحميل حسابات الدفع. تحقق من اتصالك وحاول مرة أخرى.')}</div>
      ) : accounts.length === 0 ? (
        <div className="error" role="alert">{t('لم تضف هذه الشركة حسابات دفع بعد، لذلك لا تستطيع استلام دفعة الآن. يرجى التواصل مع الشركة.')}</div>
      ) : (
        accounts.map((account, i) => <AccountCard key={`${account.accountNumber}-${i}`} account={account} />)
      )}
      <input ref={fileInput} className="sr-only" type="file" accept="image/*" aria-label={t('رفع الإيصال')} onChange={pick} />
      {receipt ? (
        <div className="receipt-preview">
          <div className="kv">
            <span className="ok-text grow">{t('تم اختيار الإيصال')}</span>
            <button type="button" className="link-btn" onClick={() => fileInput.current?.click()}>{t('استبدال')}</button>
          </div>
          <img src={preview} alt={t('الإيصال')} />
        </div>
      ) : (
        <button type="button" className="upload" disabled={busy !== ''} onClick={() => fileInput.current?.click()}>
          <strong>{busy === 'preparing' ? t('جارٍ تجهيز الصورة…') : t('اضغط لرفع الإيصال / لقطة الشاشة')}</strong>
        </button>
      )}
      {error && <div className="error" role="alert">{error}</div>}
      <button type="button" className="btn" disabled={!accounts || accounts.length === 0 || busy !== ''} onClick={submit}>
        {busy === 'sending' ? t('جارٍ الإرسال...') : t('إرسال الإيصال للتحقق')}
      </button>
    </section>
  );
}
