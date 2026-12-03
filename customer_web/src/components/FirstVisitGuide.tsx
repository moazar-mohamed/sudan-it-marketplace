import { useCallback, useEffect, useLayoutEffect, useRef, useState } from 'react';
import { createPortal } from 'react-dom';
import { useLocation, useNavigate } from 'react-router-dom';
import { useCatalog } from '../data/DataProvider';
import { t } from '../i18n';

// A short mark on this device only: the guide was seen. Nothing about the person.
const SEEN_KEY = 'sictm-v';

function seen(): boolean {
  try {
    return localStorage.getItem(SEEN_KEY) === '1';
  } catch {
    return true; // without storage it would come back on every visit
  }
}

function markSeen(): void {
  try {
    localStorage.setItem(SEEN_KEY, '1');
  } catch {
    /* nothing to remember it with */
  }
}

/** Opens the home page with the guide running, for whoever asks to see it again. */
export const GUIDE_STATE = { guide: true };

const strip = (href: string) => `.nav-links a[href="${href}"], .nav-strip a[href="${href}"]`;

const STEPS = () => [
  { target: '.hero-search', title: t('ابحث عن أي شيء'), text: t('اكتب اسم المنتج أو الماركة أو الشركة.') },
  { target: strip('/browse'), title: t('كل المنتجات'), text: t('قارن الأسعار، واطلب من الشركة مباشرة، وادفع بالتحويل البنكي.') },
  { target: strip('/browse?kind=services'), title: t('تحتاج خدمة؟'), text: t('اختر الخدمة وأرسل طلبك إلى الشركة التي تقدمها.') },
  { target: strip('/companies'), title: t('تعرّف على الشركات'), text: t('شاهد تقييماتها ومنتجاتها والمدن التي تخدمها.') },
  { target: '.nav-login', title: t('تصفّح بدون حساب'), text: t('تحتاج الحساب فقط عند الشراء أو طلب خدمة أو مراسلة شركة.') },
];
type Step = ReturnType<typeof STEPS>[number];

/** The one on screen: a link is there twice, for a wide screen and for a phone. */
const find = (step: Step): HTMLElement | null =>
  [...document.querySelectorAll<HTMLElement>(step.target)].find((el) => el.getClientRects().length > 0) ?? null;

/** Shows a first-time visitor around the home page, one button at a time. */
export function FirstVisitGuide() {
  const { profile, loading } = useCatalog();
  const location = useLocation();
  const navigate = useNavigate();
  const asked = (location.state as { guide?: boolean } | null)?.guide === true;
  const [steps, setSteps] = useState<Step[] | null>(null);

  useEffect(() => {
    if (loading || steps || (!asked && (profile || seen()))) return;
    const timer = setTimeout(() => {
      // Never over another window (the search, a maintenance notice).
      if (document.querySelector('.scrim, .maintenance')) return;
      const found = STEPS().filter(find);
      if (found.length > 0) setSteps(found);
    }, 700);
    return () => clearTimeout(timer);
  }, [loading, profile, asked, steps]);

  const close = useCallback(() => {
    markSeen();
    setSteps(null);
    if (asked) navigate('/', { replace: true, state: null });
  }, [asked, navigate]);

  return steps ? <Guide steps={steps} onClose={close} /> : null;
}

function Guide({ steps, onClose }: { steps: Step[]; onClose: () => void }) {
  const [index, setIndex] = useState(0);
  const [box, setBox] = useState<DOMRect | null>(() => find(steps[0])?.getBoundingClientRect() ?? null);
  const card = useRef<HTMLDivElement>(null);
  const [cardSize, setCardSize] = useState({ width: 320, height: 190 });
  const step = steps[index];
  const last = index === steps.length - 1;

  useLayoutEffect(() => {
    find(step)?.scrollIntoView({ block: 'center', inline: 'center' });
    const place = () => {
      const now = find(step)?.getBoundingClientRect() ?? null;
      setBox((old) => (old && now && old.left === now.left && old.top === now.top && old.width === now.width && old.height === now.height ? old : now));
      const c = card.current;
      if (c) setCardSize((old) => (old.width === c.offsetWidth && old.height === c.offsetHeight ? old : { width: c.offsetWidth, height: c.offsetHeight }));
    };
    place();
    // The page may still be settling (pictures, words that load late): follow its button.
    const follow = setInterval(place, 150);
    window.addEventListener('resize', place);
    window.addEventListener('scroll', place, true);
    return () => {
      clearInterval(follow);
      window.removeEventListener('resize', place);
      window.removeEventListener('scroll', place, true);
    };
  }, [step]);

  useEffect(() => card.current?.focus({ preventScroll: true }), [index]);

  // The page underneath waits: it neither scrolls nor takes the keyboard.
  useEffect(() => {
    const before = document.activeElement as HTMLElement | null;
    const root = document.getElementById('root');
    const overflow = document.documentElement.style.overflow;
    document.documentElement.style.overflow = 'hidden';
    root?.setAttribute('inert', '');
    const onKey = (e: KeyboardEvent) => e.key === 'Escape' && onClose();
    window.addEventListener('keydown', onKey);
    return () => {
      document.documentElement.style.overflow = overflow;
      root?.removeAttribute('inert');
      window.removeEventListener('keydown', onKey);
      before?.focus?.({ preventScroll: true });
    };
  }, [onClose]);

  const gap = 18;
  const edge = 14;
  const width = window.innerWidth;
  const height = window.innerHeight;
  const below = !box || box.bottom + gap + cardSize.height + edge <= height;
  const top = box ? (below ? box.bottom + gap : Math.max(edge, box.top - gap - cardSize.height)) : height / 3;
  const middle = box ? box.left + box.width / 2 : width / 2;
  const left = Math.min(Math.max(middle - cardSize.width / 2, edge), Math.max(edge, width - cardSize.width - edge));
  const arrow = Math.min(Math.max(middle - left, 26), cardSize.width - 26);

  return createPortal(
    <div className="guide">
      {box && <div className="guide-hole" style={{ left: box.left - 6, top: box.top - 6, width: box.width + 12, height: box.height + 12 }} />}
      <div
        ref={card}
        className="guide-card"
        role="dialog"
        aria-modal="true"
        aria-labelledby="guide-title"
        aria-describedby="guide-text"
        tabIndex={-1}
        style={{ left, top }}
      >
        {box && <span className={`guide-arrow${below ? '' : ' down'}`} style={{ left: arrow }} aria-hidden="true" />}
        <div className="guide-head">
          <strong id="guide-title">{step.title}</strong>
          <span>{t('{0} من {1}', index + 1, steps.length)}</span>
        </div>
        <p id="guide-text">{step.text}</p>
        <div className="guide-dots" aria-hidden="true">{steps.map((s, i) => <i key={s.target} className={i === index ? 'on' : ''} />)}</div>
        <div className="guide-actions">
          <button type="button" className="guide-skip" onClick={onClose}>{t('تخطي الكل')}</button>
          <span className="grow" />
          {index > 0 && <button type="button" className="guide-back" onClick={() => setIndex(index - 1)}>{t('السابق')}</button>}
          <button type="button" className="guide-next" onClick={() => (last ? onClose() : setIndex(index + 1))}>{last ? t('ابدأ التسوق') : t('التالي')}</button>
        </div>
      </div>
    </div>,
    document.body,
  );
}
