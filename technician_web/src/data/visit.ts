import { language, t } from '../i18n';

/*
 * The visit time the company fixed for an installation job (2026-11-28): a
 * day and a part of it, stored on the order as visit: { date, period }.
 */

export const VISIT_PERIODS = ['morning', 'afternoon', 'evening'] as const;
export type VisitPeriod = (typeof VISIT_PERIODS)[number];

export interface VisitSlot {
  date: string;
  period: VisitPeriod;
}

const DATE = /^20\d{2}-[01]\d-[0-3]\d$/;

export function readVisitSlot(value: unknown): VisitSlot | null {
  if (!value || typeof value !== 'object') return null;
  const { date, period } = value as { date?: unknown; period?: unknown };
  if (typeof date !== 'string' || !DATE.test(date)) return null;
  const p = VISIT_PERIODS.find((x) => x === period);
  return p ? { date, period: p } : null;
}

export const periodLabel = (period: VisitPeriod): string =>
  period === 'morning' ? t('صباحًا') : period === 'afternoon' ? t('ظهرًا') : t('مساءً');

/** «الأحد 1 ديسمبر، صباحًا» in the portal's language. */
export function visitLabel(slot: VisitSlot): string {
  const [y, m, d] = slot.date.split('-').map(Number);
  const day = new Date(y, m - 1, d).toLocaleDateString(language === 'en' ? 'en-GB' : 'ar-SD', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
  });
  return `${day}${t('، ')}${periodLabel(slot.period)}`;
}

/** Earlier visits first; a job without a fixed time after every one with a time (0 when both have none). */
export function compareVisits(a: VisitSlot | null, b: VisitSlot | null): number {
  if (a && b) return a.date === b.date ? VISIT_PERIODS.indexOf(a.period) - VISIT_PERIODS.indexOf(b.period) : a.date < b.date ? -1 : 1;
  if (a) return -1;
  if (b) return 1;
  return 0;
}
