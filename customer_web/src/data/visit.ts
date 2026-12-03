import { doc, serverTimestamp, updateDoc } from 'firebase/firestore';
import { db } from '../firebase';
import { language, t } from '../i18n';

/*
 * The technician's visit for an installation (2026-11-28): a day and a part
 * of it. The customer may suggest one (an order's `preferredVisit`); the
 * company fixes the real one (`visit`). Stored as { date: '2026-12-01',
 * period: 'morning' }, which is what firestore.rules accepts.
 */

export const VISIT_PERIODS = ['morning', 'afternoon', 'evening'] as const;
export type VisitPeriod = (typeof VISIT_PERIODS)[number];

export interface VisitSlot {
  date: string;
  period: VisitPeriod;
}

const DATE = /^20\d{2}-[01]\d-[0-3]\d$/;

/** A stored slot, or null when there is none (or it is not one). */
export function readVisitSlot(value: unknown): VisitSlot | null {
  if (!value || typeof value !== 'object') return null;
  const { date, period } = value as { date?: unknown; period?: unknown };
  if (typeof date !== 'string' || !DATE.test(date)) return null;
  const p = VISIT_PERIODS.find((x) => x === period);
  return p ? { date, period: p } : null;
}

export const periodLabel = (period: VisitPeriod): string =>
  period === 'morning' ? t('صباحًا') : period === 'afternoon' ? t('ظهرًا') : t('مساءً');

/** «الأحد 1 ديسمبر، صباحًا» in the reader's language. */
export function visitLabel(slot: VisitSlot): string {
  const [y, m, d] = slot.date.split('-').map(Number);
  const day = new Date(y, m - 1, d).toLocaleDateString(language === 'ar' ? 'ar-SD' : 'en-GB', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
  });
  return `${day}${t('، ')}${periodLabel(slot.period)}`;
}

/** 'YYYY-MM-DD' of [date] in local time. */
export function isoDay(date: Date): string {
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

/** The first day a visit can be asked for: tomorrow. */
export const firstVisitDay = (now = new Date()): string => isoDay(new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1));

/** The customer suggests (or changes) the visit time of their installation order. */
export async function suggestVisit(orderId: string, slot: VisitSlot): Promise<void> {
  await updateDoc(doc(db, 'orders', orderId), {
    preferredVisit: { date: slot.date, period: slot.period },
    updatedAt: serverTimestamp(),
  });
}
