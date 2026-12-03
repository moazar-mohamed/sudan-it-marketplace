import { useState } from 'react';
import { VisitPicker } from '../components/VisitPicker';
import { suggestVisit, visitLabel, type VisitPeriod } from '../data/visit';
import { Link, useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { EmptyState, Skeleton } from '../components/Bits';
import { Icon, PATHS } from '../components/Icon';
import { ReviewCard } from '../components/ReviewCard';
import { PageTitle } from '../components/PageTitle';
import { openOrderChat } from '../data/chats';
import { useAccount, useCatalog } from '../data/DataProvider';
import { formatDateTime, formatPrice } from '../data/format';
import { useOrder } from '../data/hooks';
import { mapsPointUrl, mapsSearchUrl } from '../data/maps';
import { ReceiptButton } from '../components/ReceiptButton';
import { CANCEL_REQUEST_MAX, canRequestCancel, cancelledLines, isAwaitingVerification, ORDER_STATUS, paymentLabel, requestCancel, shortOrderId } from '../data/orders';
import { displayPhone } from '../data/phone';
import { orderReviewSubject } from '../data/reviews';
import { techChatUnread, useTechChat } from '../data/techChat';
import type { Order, OrderStatus } from '../data/types';
import { cityName } from '../data/cities';
import { t } from '../i18n';
import { BusyLabel } from '../components/BusyLabel';

const STEPS: OrderStatus[] = ['processing', 'out_for_delivery', 'completed'];

function StepTracker({ status }: { status: OrderStatus }) {
  const current = STEPS.indexOf(status);
  const done = status === 'completed';
  return (
    <ol className="steps">
      {STEPS.map((step, i) => (
        <li key={step} className={i < current || done ? 'done' : i === current ? 'now' : ''} aria-current={i === current ? 'step' : undefined}>
          <span className="step-dot">{i < current || done ? '✓' : i + 1}</span>
          <span>{ORDER_STATUS[step].label}</span>
        </li>
      ))}
    </ol>
  );
}

function pickupText(order: Order): string {
  return order.deliveryAddress.replace(/^Pickup:\s*/, '').replace(/^Company pickup location.*$/, t('موقع استلام الشركة (ستؤكده الشركة عبر الهاتف)'));
}

function DeliveryCard({ order }: { order: Order }) {
  const { cities, companies } = useCatalog();
  const pickup = order.deliveryMethod === 'pickup';
  const hasPoint = order.deliveryLatitude !== null && order.deliveryLongitude !== null;
  const city = cities.find((c) => c.id === order.deliveryCityId);
  const company = companies.find((c) => c.id === order.companyId);
  const text = pickup ? pickupText(order) : order.deliveryAddress.trim();
  const mapLink = hasPoint
    ? mapsPointUrl(order.deliveryLatitude!, order.deliveryLongitude!)
    : !pickup && text
      ? mapsSearchUrl(text)
      : pickup && company?.latitude != null && company.longitude != null
        ? mapsPointUrl(company.latitude, company.longitude)
        : null;
  return (
    <section className="tile">
      <h2>{pickup ? t('تفاصيل الاستلام') : t('تفاصيل التوصيل')}</h2>
      <dl className="specs">
        <div><dt>{t('العنوان')}</dt><dd>{text || (hasPoint ? t('محدد على الخريطة') : '—')}</dd></div>
        {!pickup && city && <div><dt>{t('مدينة التوصيل')}</dt><dd>{cityName(city)}</dd></div>}
        <div><dt>{t('هاتف التواصل')}</dt><dd dir="ltr">{displayPhone(order.contactPhone)}</dd></div>
        {order.installationSelected && <div><dt>{t('نوع الطلب')}</dt><dd>{t('منتج + تركيب (+')}{formatPrice(order.installationFee)})</dd></div>}
        <div><dt>{t('تاريخ الطلب')}</dt><dd dir="ltr">{formatDateTime(order.createdAt)}</dd></div>
      </dl>
      {mapLink && (
        <a className="more" href={mapLink} target="_blank" rel="noreferrer">
          {pickup ? t('عرض موقع الشركة') : hasPoint ? t('فتح موقع التوصيل') : t('البحث عن العنوان في الخريطة')}
        </a>
      )}
    </section>
  );
}

/** An order older than conversations gets its conversation here, on first use. */
function OpenChatButton({ order }: { order: Order }) {
  const navigate = useNavigate();
  const profile = useAccount();
  const [error, setError] = useState('');
  const [opening, setOpening] = useState(false);
  function open() {
    // One press opens it; more presses while it opens do nothing.
    if (opening) return;
    setOpening(true);
    setError('');
    openOrderChat(profile.id, order).then(
      (id) => navigate(`/chats/${id}`),
      () => {
        setOpening(false);
        setError(t('تعذر بدء المحادثة. يرجى المحاولة مرة أخرى.'));
      },
    );
  }
  return (
    <>
      <button className="btn-line contact" disabled={opening} aria-busy={opening} onClick={open}>
        <BusyLabel busy={opening} busyText={t('جارٍ فتح المحادثة…')}>
          <Icon d={PATHS.chat} size={18} />
          {t('فتح المحادثة')}
        </BusyLabel>
      </button>
      {error && <div className="error" role="alert">{error}</div>}
    </>
  );
}

/**
 * The customer's way to ask the company to cancel: the request and its state
 * (waiting, or declined with the company's reason, after which they may ask
 * again). The company accepts by cancelling the order.
 */
function CancelRequestCard({ order }: { order: Order }) {
  const profile = useAccount();
  const [open, setOpen] = useState(false);
  const [note, setNote] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  if (order.orderStatus !== 'processing') return null;

  async function send() {
    if (note.trim() === '' || busy) return;
    setBusy(true);
    setError('');
    try {
      await requestCancel(profile.id, order, note);
      setOpen(false);
      setNote('');
    } catch {
      setError(t('تعذّر إرسال طلب الإلغاء. يرجى المحاولة مرة أخرى.'));
    } finally {
      setBusy(false);
    }
  }

  return (
    <section className="tile cancel-request">
      <h2>{t('إلغاء الطلب')}</h2>
      {order.cancelRequestStatus === 'pending' ? (
        <div className="notice-bar warn">
          <strong>{t('طلبت إلغاء هذا الطلب: بانتظار رد الشركة.')}</strong>
          {order.cancelRequestNote && <p>{t('السبب: {0}', order.cancelRequestNote)}</p>}
        </div>
      ) : (
        <>
          {order.cancelRequestStatus === 'declined' && (
            <div className="notice-bar bad">
              <strong>{t('رفضت الشركة طلب الإلغاء.')}</strong>
              {order.cancelRequestReply && <p>{t('ردّ الشركة: {0}', order.cancelRequestReply)}</p>}
            </div>
          )}
          {canRequestCancel(order) && !open && (
            <>
              <p className="pmeta">{t('دفعت مبلغ هذا الطلب، لذلك تُلغيه الشركة بعد موافقتها وتعيد إليك المبلغ.')}</p>
              <button type="button" className="btn-line" onClick={() => setOpen(true)}>{t('طلب إلغاء الطلب')}</button>
            </>
          )}
          {open && (
            <div className="stack" style={{ gap: 10 }}>
              <textarea rows={3} maxLength={CANCEL_REQUEST_MAX} placeholder={t('لماذا تريد الإلغاء؟')} aria-label={t('سبب الإلغاء')} value={note} onChange={(e) => setNote(e.target.value)} />
              {error && <div className="error" role="alert">{error}</div>}
              <div className="buy-row">
                <button type="button" className="btn-line" onClick={() => setOpen(false)}>{t('رجوع')}</button>
                <button type="button" className="btn-solid" disabled={busy || note.trim() === ''} aria-busy={busy} onClick={send}>
                  <BusyLabel busy={busy}>{t('إرسال طلب الإلغاء')}</BusyLabel>
                </button>
              </div>
            </div>
          )}
        </>
      )}
    </section>
  );
}

/**
 * The technician's visit time for an installation: the one the company fixed,
 * or the customer's suggestion (which they can change until the company fixes it).
 */
function VisitCard({ order }: { order: Order }) {
  const [editing, setEditing] = useState(false);
  const [date, setDate] = useState(order.preferredVisit?.date ?? '');
  const [period, setPeriod] = useState<VisitPeriod | ''>(order.preferredVisit?.period ?? '');
  const [busy, setBusy] = useState(false);
  const [failed, setFailed] = useState(false);
  if (!order.installationSelected || order.orderStatus === 'cancelled') return null;
  const canSuggest = order.visit === null && order.orderStatus === 'processing';

  const save = async () => {
    if (!date || !period) return;
    setBusy(true);
    setFailed(false);
    try {
      await suggestVisit(order.id, { date, period });
      setEditing(false);
    } catch {
      setFailed(true);
    } finally {
      setBusy(false);
    }
  };

  return (
    <section className="tile visit-card" aria-label={t('موعد زيارة الفني')}>
      <h2>{t('موعد زيارة الفني')}</h2>
      {order.visit ? (
        <p className="visit-fixed"><Icon d={PATHS.wrench} size={18} /> <strong>{visitLabel(order.visit)}</strong></p>
      ) : order.preferredVisit ? (
        <p className="pmeta">{t('اقترحت: {0}. بانتظار تثبيت الشركة للموعد.', visitLabel(order.preferredVisit))}</p>
      ) : (
        <p className="pmeta">{t('لم يُحدَّد موعد بعد. تحدده الشركة وتخبرك به، ويمكنك اقتراح وقت يناسبك.')}</p>
      )}
      {canSuggest && !editing && (
        <button type="button" className="btn-line" style={{ marginTop: 10 }} onClick={() => setEditing(true)}>
          {order.preferredVisit ? t('تغيير الوقت المقترح') : t('اقترح وقتًا يناسبك')}
        </button>
      )}
      {canSuggest && editing && (
        <>
          <VisitPicker date={date} period={period} onChange={(d, p) => { setDate(d); setPeriod(d ? p : ''); }} />
          {failed && <div className="error" role="alert">{t('تعذر حفظ الوقت المقترح. حاول مرة أخرى.')}</div>}
          <div className="how-actions" style={{ marginTop: 12 }}>
            <button type="button" className="btn-solid" disabled={busy || !date || !period} onClick={() => void save()}>{t('إرسال الاقتراح')}</button>
            <button type="button" className="btn-line" onClick={() => setEditing(false)}>{t('إلغاء')}</button>
          </div>
        </>
      )}
    </section>
  );
}

/** The technician the company sent, with the way to message them (only once one is assigned). */
function TechnicianRow({ order }: { order: Order }) {
  const { chat } = useTechChat(order.id);
  if (order.technicianId === null) return null;
  const name = order.technicianName.trim();
  return (
    <div className="tech-row">
      <Icon d={PATHS.wrench} size={18} />
      <span className="grow">
        <strong>{name || t('الفني')}</strong>
        <span className="pmeta" style={{ display: 'block' }}>{t('الفني الذي أرسلته الشركة لطلبك')}</span>
      </span>
      {techChatUnread(chat) && <span className="chat-dot" role="img" aria-label={t('رسالة جديدة من الفني')} />}
      <Link to={`/orders/${order.id}/technician`} className="btn-line">
        <Icon d={PATHS.chat} size={18} />
        {t('تواصل مع الفني')}
      </Link>
    </div>
  );
}

export function OrderDetailsPage() {
  const { id = '' } = useParams();
  const [params] = useSearchParams();
  const { order, loaded } = useOrder(id);
  const placed = params.get('placed') === '1';

  if (!loaded) return <main className="stack narrow"><Skeleton height={420} /></main>;
  if (!order) {
    return (
      <main className="stack">
        <EmptyState title={t('تعذر تحميل الطلب')}>
          <Link to="/orders" className="pill">{t('طلباتي')}</Link>
        </EmptyState>
      </main>
    );
  }

  const status = ORDER_STATUS[order.orderStatus];
  const payment = paymentLabel(order);
  const awaiting = isAwaitingVerification(order);
  const cancelled = order.orderStatus === 'cancelled';
  const delivery = order.deliveryMethod === 'delivery';

  return (
    <main className="stack narrow">
      <PageTitle title={`${t('طلب #')}${shortOrderId(order.id)}`} />
      <h1 className="page-title">{t('طلب #')}<span dir="ltr">{shortOrderId(order.id)}</span></h1>

      {placed && awaiting && (
        <section className="tile pending">
          <span className="status warn">{t('بانتظار التحقق')}</span>
          <h2>{t('تم إرسال طلبك: بانتظار الشركة')}</h2>
          <p>{t('أُرسل طلبك وإيصال التحويل إلى الشركة. الإيصال ليس تأكيداً للدفع: تتحقق الشركة من وصول المبلغ ثم تؤكده.')}</p>
          <div className="buy-row">
            <Link to="/orders" className="btn-line">{t('عرض في طلباتي')}</Link>
            <Link to="/" className="btn-solid">{t('العودة إلى السوق')}</Link>
          </div>
        </section>
      )}

      <section className="tile">
        <div className="tile-head">
          <h2>{t('حالة الطلب')}</h2>
          <span className={`status ${status.tone}`}>{status.label}</span>
        </div>
        {cancelled ? (
          <div className="cancelled">
            <strong>{t('أُلغي هذا الطلب')}</strong>
            {cancelledLines(order).map((line) => <p key={line}>{line}</p>)}
          </div>
        ) : (
          <StepTracker status={order.orderStatus} />
        )}
      </section>

      {order.orderStatus === 'completed' && <ReviewCard subject={orderReviewSubject(order)} />}

      <CancelRequestCard order={order} />

      <VisitCard order={order} />

      <section className="tile">
        <h2>{t('التواصل')}</h2>
        <OpenChatButton order={order} />
        <TechnicianRow order={order} />
      </section>

      <section className="tile">
        <h2>{t('المنتج المطلوب')}</h2>
        <Link to={`/product/${order.productId}`} className="pname" style={{ display: 'block', marginTop: 12 }}>{order.productName}</Link>
        <div className="pmeta">{order.companyName}</div>
        <dl className="specs">
          <div><dt>{t('سعر الوحدة')}</dt><dd>{formatPrice(order.unitPrice)}</dd></div>
          <div><dt>{t('الكمية')}</dt><dd>{order.quantity}</dd></div>
        </dl>
      </section>

      <DeliveryCard order={order} />

      <section className="tile">
        <div className="tile-head">
          <h2>{t('حالة الدفع')}</h2>
          <span className={`status ${payment.tone}`}>{payment.label}</span>
        </div>
        {order.receiptFileName && (
          <div className="location-row">
            <span className="ok-text">{t('الإيصال مرفق')}</span>
            <span className="pmeta" dir="ltr">{order.receiptFileName}</span>
            <ReceiptButton orderId={order.id} />
          </div>
        )}
        {awaiting && <div className="note" style={{ marginTop: 12 }}>{t('المنتج غير محجوز لك بعد: لا يُخصم من المخزون إلا عندما تؤكد الشركة دفعك. وإذا نفد قبل ذلك، قد تلغي الشركة الطلب وتعيد إليك المبلغ المحوّل خارج التطبيق.')}</div>}
        {order.paymentStatus === 'confirmed' && !cancelled && <div className="ok-note">{t('أكدت الشركة دفعك، والمنتج محجوز لطلبك.')}</div>}
      </section>

      <section className="tile">
        <dl className="specs" style={{ marginTop: 0 }}>
          <div><dt>{t('إجمالي المنتج')}</dt><dd>{formatPrice(order.productSubtotal)}</dd></div>
          {order.installationSelected && <div><dt>{t('رسوم التركيب')}</dt><dd>+{formatPrice(order.installationFee)}</dd></div>}
          {delivery && order.deliveryFee > 0 && <div><dt>{t('رسوم التوصيل')}</dt><dd>{formatPrice(order.deliveryFee)}</dd></div>}
          <div className="total-row"><dt>{t('الإجمالي')}</dt><dd>{formatPrice(order.totalAmount)}</dd></div>
        </dl>
      </section>
    </main>
  );
}
