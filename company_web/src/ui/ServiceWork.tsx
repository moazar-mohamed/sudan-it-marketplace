import { useState } from 'react';
import { money, parseNumber } from '../data/format';
import { useReceipt } from '../data/receipts';
import { answerPayment, saveAgreement, waitsForPayment, type ServiceRequest } from '../data/services';
import type { Technician } from '../data/types';
import { VISIT_PERIODS, firstVisitDay, periodLabel, visitLabel, type VisitPeriod } from '../data/visit';
import { t } from '../i18n';
import { Banner, Chip, Spinner } from './kit';
import { TechChatView } from './TechChatView';
import { useToast } from './toast';

/** An accepted service request's agreement (price, payment, visit, technician), its payment and its technician's chat. */
export function ServiceWork({ request: r, technicians, senderName }: { request: ServiceRequest; technicians: Technician[] | null; senderName: string }) {
  return (
    <>
      {r.status === 'pending' && r.preferredVisit && <div className="sub">{t('اقترح العميل: {0}', visitLabel(r.preferredVisit))}</div>}
      {r.status === 'accepted' && <AgreementForm key={r.id} request={r} technicians={technicians} senderName={senderName} />}
      {r.status !== 'accepted' && r.agreedPrice !== null && <Summary request={r} />}
      {r.agreedPrice !== null && <Payment request={r} senderName={senderName} />}
      {r.technicianId && <TechChatView order={{ id: `svc__${r.id}__${r.technicianId}`, technicianName: r.technicianName, customerName: r.customerName }} />}
    </>
  );
}

function Summary({ request: r }: { request: ServiceRequest }) {
  return (
    <div className="sub">
      {t('السعر المتفق عليه')}: <b className="num">{money(r.agreedPrice)}</b> SDG
      {r.visit && <> · {visitLabel(r.visit)}</>}
      {r.technicianName && <> · {t('الفني')}: {r.technicianName}</>}
    </div>
  );
}

function AgreementForm({ request: r, technicians, senderName }: { request: ServiceRequest; technicians: Technician[] | null; senderName: string }) {
  const toast = useToast();
  const start = r.visit ?? r.preferredVisit;
  const startPrice = r.agreedPrice ?? r.price;
  const [price, setPrice] = useState(startPrice === null ? '' : String(startPrice));
  const [timing, setTiming] = useState<'before' | 'after'>(r.paymentTiming ?? 'after');
  const [date, setDate] = useState(start?.date ?? '');
  const [period, setPeriod] = useState<VisitPeriod>(start?.period ?? 'morning');
  const [technicianId, setTechnicianId] = useState(r.technicianId);
  const [busy, setBusy] = useState(false);
  // The price and when it is paid are fixed once a receipt was sent (as the rules say).
  const paid = r.paymentStatus === 'submitted' || r.paymentStatus === 'confirmed';
  const value = parseNumber(price);
  const valid = value !== null && value > 0;
  const active = (technicians ?? []).filter((x) => x.isActive || x.id === r.technicianId);

  const save = async () => {
    if (!valid || value === null) return;
    const tech = active.find((x) => x.id === technicianId);
    setBusy(true);
    try {
      const told = await saveAgreement(
        r,
        { price: value, timing, visit: date ? { date, period } : null, technician: tech ? { id: tech.id, name: tech.fullName } : null },
        senderName,
      );
      toast(told ? t('حُفظ الاتفاق وأُبلغ العميل.') : t('حُفظ الاتفاق. لم تصل الرسالة للعميل، أخبره من المحادثة.'), told ? 'ok' : 'info');
    } catch {
      toast(t('تعذّر حفظ الاتفاق. ربما تغيّرت حالة الطلب.'), 'err');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="stack" style={{ gap: 10, borderTop: '1px solid var(--line)', paddingTop: 10 }} role="group" aria-label={t('الاتفاق مع العميل')}>
      <div className="row" style={{ justifyContent: 'space-between' }}><b>{t('الاتفاق مع العميل')}</b>{r.agreedPrice === null && <Chip tone="warn">{t('لم يُسجَّل')}</Chip>}</div>
      {r.preferredVisit && <div className="sub">{t('اقترح العميل: {0}', visitLabel(r.preferredVisit))}</div>}
      <div className="sfx"><input className="inp ltr" inputMode="decimal" placeholder={t('السعر المتفق عليه')} aria-label={t('السعر المتفق عليه')} value={price} disabled={paid} onChange={(e) => setPrice(e.target.value)} /><span>SDG</span></div>
      <select className="inp" value={timing} disabled={paid} aria-label={t('وقت الدفع')} onChange={(e) => setTiming(e.target.value as 'before' | 'after')}>
        <option value="before">{t('الدفع قبل الزيارة')}</option>
        <option value="after">{t('الدفع بعد إكمال العمل')}</option>
      </select>
      <div className="row" style={{ flexWrap: 'wrap' }}>
        <input className="inp" type="date" min={firstVisitDay()} value={date} onChange={(e) => setDate(e.target.value)} aria-label={t('يوم الزيارة')} style={{ flex: '1 1 140px' }} />
        <select className="inp" value={period} onChange={(e) => setPeriod(e.target.value as VisitPeriod)} aria-label={t('الفترة')} style={{ flex: '1 1 110px' }}>
          {VISIT_PERIODS.map((p) => <option key={p} value={p}>{periodLabel(p)}</option>)}
        </select>
      </div>
      <select className="inp" value={technicianId} onChange={(e) => setTechnicianId(e.target.value)} aria-label={t('اختر الفني')}>
        <option value="" disabled={r.technicianId !== ''}>{t('اختر الفني…')}</option>
        {active.map((x) => <option key={x.id} value={x.id}>{x.fullName}{x.isAvailable ? '' : t(' (غير متاح)')}</option>)}
      </select>
      <button type="button" className="btn sm" disabled={!valid || busy} onClick={() => void save()}>{busy && <Spinner />}{r.agreedPrice === null ? t('حفظ الاتفاق') : t('تحديث الاتفاق')}</button>
      {paid && <span className="sub">{t('أرسل العميل الإيصال، فلا يتغيّر السعر ولا وقت الدفع.')}</span>}
    </div>
  );
}

function Payment({ request: r, senderName }: { request: ServiceRequest; senderName: string }) {
  const toast = useToast();
  const [busy, setBusy] = useState(false);
  const [open, setOpen] = useState(false);
  const answer = async (ok: boolean) => {
    setBusy(true);
    try {
      await answerPayment(r, ok, senderName);
      toast(ok ? t('تم تأكيد الدفع.') : t('رُفض الإيصال، ويستطيع العميل إرسال غيره.'), 'ok');
    } catch {
      toast(t('تعذّر تحديث الدفع.'), 'err');
    } finally {
      setBusy(false);
    }
  };
  if (r.paymentStatus === 'none' || r.paymentStatus === 'rejected') {
    return (
      <Banner tone="warn" icon="alert" tight>
        {r.paymentStatus === 'rejected'
          ? t('رفضت الإيصال. بانتظار إيصال جديد من العميل.')
          : waitsForPayment(r)
            ? t('بانتظار إيصال العميل. لا يبدأ العمل قبل تأكيد الدفع.')
            : t('يدفع العميل بعد إكمال العمل.')}
      </Banner>
    );
  }
  return (
    <div className="stack" style={{ gap: 8 }}>
      <div className="row" style={{ justifyContent: 'space-between' }}>
        <b>{t('إيصال التحويل')}</b>
        {r.paymentStatus === 'confirmed' ? <Chip tone="ok">{t('الدفع مؤكد')}</Chip> : <Chip tone="warn">{t('بانتظار التأكيد')}</Chip>}
      </div>
      <button type="button" className="btn sm" onClick={() => setOpen(!open)}>{open ? t('إخفاء الإيصال') : t('عرض الإيصال')}</button>
      {open && <Receipt requestId={r.id} version={String(r.updatedAt?.getTime() ?? '')} />}
      {r.paymentStatus === 'submitted' && r.status !== 'cancelled' && (
        <div className="row">
          <button type="button" className="btn sm p grow" disabled={busy} onClick={() => void answer(true)}>{busy && <Spinner />}{t('تأكيد الدفع')}</button>
          <button type="button" className="btn sm d grow" disabled={busy} onClick={() => void answer(false)}>{t('رفض الإيصال')}</button>
        </div>
      )}
    </div>
  );
}

function Receipt({ requestId, version }: { requestId: string; version: string }) {
  const receipt = useReceipt(requestId, 'service_receipts', version);
  if (receipt.status === 'loading') return <Spinner />;
  if (receipt.status !== 'ready') return <span className="sub">{receipt.status === 'none' ? t('لا يوجد إيصال محفوظ لهذا الطلب.') : t('تعذّر تحميل الإيصال.')}</span>;
  return <a href={receipt.url} target="_blank" rel="noreferrer"><img src={receipt.url} alt={t('إيصال التحويل الذي رفعه العميل')} style={{ width: '100%', borderRadius: 8 }} /></a>;
}
