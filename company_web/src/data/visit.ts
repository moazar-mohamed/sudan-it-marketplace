import { doc, getDoc, serverTimestamp, updateDoc } from 'firebase/firestore';
import { db } from '../firebase';
import { language, t } from '../i18n';
import { sendChatMessage } from './chat';
import { sendJobChatMessage } from './jobChat';
import type { Order } from './types';

/*
 * The technician's visit for an installation (2026-11-28): a day and a part
 * of it. The customer may suggest one (`preferredVisit`); the company fixes
 * the real one (`visit`), which firestore.rules allows only on an
 * installation order that is still open.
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

/** «الأحد 1 ديسمبر، صباحًا» in the panel's language. */
export function visitLabel(slot: VisitSlot): string {
  const [y, m, d] = slot.date.split('-').map(Number);
  const day = new Date(y, m - 1, d).toLocaleDateString(language === 'en' ? 'en-GB' : 'ar-SD', {
    weekday: 'long',
    day: 'numeric',
    month: 'long',
  });
  return `${day}${t('، ')}${periodLabel(slot.period)}`;
}

export function isoDay(date: Date): string {
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())}`;
}

export const firstVisitDay = (now = new Date()): string => isoDay(new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1));

/** Same day and part of the day. */
export const sameSlot = (a: VisitSlot | null, b: VisitSlot | null): boolean =>
  a !== null && b !== null && a.date === b.date && a.period === b.period;

/**
 * Fixes (or moves) the visit, then tells the customer in the order's chat and
 * the technician in the job's chat: both reach their phones through the push
 * relay as messages. The messages are best effort; the time is saved first.
 */
export async function setVisit(order: Order, slot: VisitSlot, senderName: string): Promise<{ toldCustomer: boolean; toldTechnician: boolean }> {
  const moved = order.visit !== null;
  await updateDoc(doc(db, 'orders', order.id), {
    visit: { date: slot.date, period: slot.period },
    updatedAt: serverTimestamp(),
  });
  const label = visitLabel(slot);
  const toldCustomer = await sendChatMessage(
    order.id,
    moved ? t('تغيّر موعد زيارة الفني إلى: {0}.', label) : t('موعد زيارة الفني لتركيب طلبك: {0}.', label),
    senderName,
  ).catch(() => false);
  let toldTechnician = false;
  if (order.technicianId) {
    const exists = await getDoc(doc(db, 'jobChats', order.id)).then((s) => s.exists()).catch(() => false);
    toldTechnician = await sendJobChatMessage(
      order,
      moved ? t('تغيّر موعد الزيارة إلى: {0}.', label) : t('موعد الزيارة: {0}.', label),
      senderName,
      exists,
    ).catch(() => false);
  }
  return { toldCustomer, toldTechnician };
}
