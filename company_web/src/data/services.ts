import { collection, deleteField, doc, type DocumentData, type Query, getDoc, onSnapshot, query, serverTimestamp, setDoc, Timestamp, updateDoc, where } from 'firebase/firestore';
import { useEffect, useState } from 'react';
import { db } from '../firebase';
import { mapCatalogService, mapCompanyService, toDate } from './mappers';
import { sendChatMessage } from './chat';
import { money } from './format';
import { sendNotice } from './notify';
import { readVisitSlot, sameSlot, visitLabel, type VisitSlot } from './visit';
import type { CatalogService, CompanyService, OfferBadge } from './types';
import { t } from '../i18n';

export type RequestStatus = 'pending' | 'accepted' | 'rejected' | 'in_progress' | 'completed' | 'cancelled';

export interface ServiceRequest {
  id: string;
  customerId: string;
  customerName: string;
  serviceName: string;
  details: string;
  address: string;
  contactPhone: string;
  price: number | null;
  status: RequestStatus;
  createdAt: Date;
  /** The time the customer would like, and the one the company fixed. */
  preferredVisit: VisitSlot | null;
  visit: VisitSlot | null;
  agreedPrice: number | null;
  paymentTiming: 'before' | 'after' | null;
  /** The receipt: none yet, sent, confirmed, or refused (the customer sends another). */
  paymentStatus: 'none' | 'submitted' | 'confirmed' | 'rejected';
  technicianId: string;
  technicianName: string;
  updatedAt: Date | null;
}

const statusOf = (v: unknown): RequestStatus =>
  v === 'accepted' || v === 'rejected' || v === 'in_progress' || v === 'completed' || v === 'cancelled' ? v : 'pending';

function live<T>(make: () => Query, map: (id: string, d: DocumentData) => T, deps: unknown[]): T[] | null {
  const [list, setList] = useState<T[] | null>(null);
  useEffect(
    () => onSnapshot(make(), (s) => setList(s.docs.map((d) => map(d.id, d.data()))), () => setList([])),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    deps,
  );
  return list;
}

export const useCompanyServices = (companyId: string): CompanyService[] | null =>
  live(() => query(collection(db, 'company_services'), where('companyId', '==', companyId)), mapCompanyService, [companyId]);

/** The active services of the platform catalogue plus this company's own (others' own services are theirs). */
export function useCatalogServices(companyId: string): CatalogService[] | null {
  const all = live(() => query(collection(db, 'services'), where('isActive', '==', true)), mapCatalogService, []);
  return all === null ? null : all.filter((s) => !s.ownerCompanyId || s.ownerCompanyId === companyId);
}

/** Every service the company has ever linked, inactive ones included, by id (to name a link whose service was switched off). */
export function useServiceNames(services: CatalogService[] | null): Map<string, CatalogService> {
  return new Map((services ?? []).map((s) => [s.id, s]));
}

export function useServiceRequests(companyId: string): ServiceRequest[] | null {
  const list = live<ServiceRequest>(
    () => query(collection(db, 'service_requests'), where('companyId', '==', companyId)),
    (id, d) => ({
      id,
      customerId: String(d.customerId ?? ''),
      customerName: String(d.customerName ?? ''),
      serviceName: String(d.serviceName ?? ''),
      details: String(d.details ?? ''),
      address: String(d.address ?? ''),
      contactPhone: String(d.contactPhone ?? ''),
      price: typeof d.price === 'number' ? d.price : null,
      status: statusOf(d.status),
      createdAt: toDate(d.createdAt) ?? new Date(),
      preferredVisit: readVisitSlot(d.preferredVisit),
      visit: readVisitSlot(d.visit),
      agreedPrice: typeof d.agreedPrice === 'number' ? d.agreedPrice : null,
      paymentTiming: d.paymentTiming === 'before' || d.paymentTiming === 'after' ? d.paymentTiming : null,
      paymentStatus: d.paymentStatus === 'submitted' || d.paymentStatus === 'confirmed' || d.paymentStatus === 'rejected' ? d.paymentStatus : 'none',
      technicianId: String(d.technicianId ?? ''),
      technicianName: String(d.technicianName ?? ''),
      updatedAt: toDate(d.updatedAt),
    }),
    [companyId],
  );
  return list === null ? null : [...list].sort((a, b) => b.createdAt.getTime() - a.createdAt.getTime());
}

const NO_OFFER = { offerPrice: null, offerEndsAt: null, offerBadge: null };

export class ServiceError extends Error {
  constructor(readonly problem: 'exists' | 'price-below-offer' | 'category' | 'failed') {
    super(problem);
  }
}

/** Starts offering a catalogue service (one document per company + service; an old one is switched back on). */
export async function addCompanyService(companyId: string, serviceId: string, price: number | null, note: string): Promise<void> {
  const ref = doc(db, 'company_services', `${companyId}_${serviceId}`);
  const existing = await getDoc(ref);
  if (existing.exists()) {
    if (existing.data().isActive === true) throw new ServiceError('exists');
    // An offer from before it was removed does not come back.
    await updateDoc(ref, { isActive: true, price, note: note.trim(), ...NO_OFFER, updatedAt: serverTimestamp() });
    return;
  }
  await setDoc(ref, {
    id: ref.id,
    companyId,
    serviceId,
    isActive: true,
    price,
    note: note.trim(),
    ...NO_OFFER,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });
}

/** Changes the company's price and note; a running offer must stay below the price. */
export async function updateCompanyService(link: CompanyService, price: number | null, note: string): Promise<void> {
  const hasOffer = link.offerPrice !== null;
  const offerRuns = hasOffer && (link.offerEndsAt === null || link.offerEndsAt.getTime() > Date.now());
  if (hasOffer && (price === null || price <= (link.offerPrice as number))) {
    if (offerRuns) throw new ServiceError('price-below-offer');
    await updateDoc(doc(db, 'company_services', link.id), { price, note: note.trim(), ...NO_OFFER, updatedAt: serverTimestamp() });
    return;
  }
  await updateDoc(doc(db, 'company_services', link.id), { price, note: note.trim(), updatedAt: serverTimestamp() });
}

/** Stops (or resumes) offering a service. Past requests are kept. */
export async function setServiceActive(link: CompanyService, active: boolean): Promise<void> {
  await updateDoc(doc(db, 'company_services', link.id), {
    isActive: active,
    ...(active ? NO_OFFER : {}),
    updatedAt: serverTimestamp(),
  });
}

export async function setServiceOffer(
  linkId: string,
  offer: { offerPrice: number | null; offerEndsAt: Date | null; offerBadge: OfferBadge | null },
): Promise<void> {
  await updateDoc(doc(db, 'company_services', linkId), {
    offerPrice: offer.offerPrice,
    offerEndsAt: offer.offerPrice === null || !offer.offerEndsAt ? null : Timestamp.fromDate(offer.offerEndsAt),
    offerBadge: offer.offerPrice === null ? null : offer.offerBadge,
    updatedAt: serverTimestamp(),
  });
}

/** Creates a service owned by this company and starts offering it; if offering fails, the new service is switched off again. */
export async function createOwnService(
  companyId: string,
  input: { categoryId: string; name: string; description: string; price: number | null; note: string },
): Promise<void> {
  const ref = doc(collection(db, 'services'));
  try {
    await setDoc(ref, {
      id: ref.id,
      categoryId: input.categoryId,
      name: input.name.trim(),
      description: input.description.trim(),
      isActive: true,
      ownerCompanyId: companyId,
      createdAt: serverTimestamp(),
    });
  } catch {
    throw new ServiceError('category');
  }
  try {
    await addCompanyService(companyId, ref.id, input.price, input.note);
  } catch (e) {
    await updateDoc(ref, { isActive: false }).catch(() => undefined);
    throw e;
  }
}

/** Edits a service this company created (name, description, category). */
export async function updateOwnService(
  serviceId: string,
  input: { categoryId: string; name: string; description: string },
): Promise<void> {
  await updateDoc(doc(db, 'services', serviceId), {
    categoryId: input.categoryId,
    name: input.name.trim(),
    description: input.description.trim(),
  });
}

/** Stops offering an own service and hides the service itself. */
export async function removeOwnService(link: CompanyService): Promise<void> {
  await updateDoc(doc(db, 'company_services', link.id), { isActive: false, updatedAt: serverTimestamp() });
  await updateDoc(doc(db, 'services', link.serviceId), { isActive: false });
}

const NEXT: Partial<Record<RequestStatus, RequestStatus[]>> = {
  pending: ['accepted', 'rejected'],
  accepted: ['in_progress'],
  in_progress: ['completed'],
};
export const nextRequestStatuses = (s: RequestStatus): RequestStatus[] => NEXT[s] ?? [];

export const REQUEST_LABEL: Record<RequestStatus, string> = {
  pending: t('جديد'),
  accepted: t('مقبول'),
  rejected: t('مرفوض'),
  in_progress: t('قيد التنفيذ'),
  completed: t('مكتمل'),
  cancelled: t('ألغاه العميل'),
};

export async function setRequestStatus(request: ServiceRequest, status: RequestStatus): Promise<boolean> {
  await updateDoc(doc(db, 'service_requests', request.id), { status, updatedAt: serverTimestamp() });
  const type =
    status === 'accepted' ? 'service_request_accepted'
    : status === 'rejected' ? 'service_request_rejected'
    : status === 'in_progress' ? 'service_request_in_progress'
    : status === 'completed' ? 'service_request_completed'
    : null;
  if (!type) return true;
  return sendNotice({ type, recipientType: 'customer', recipientId: request.customerId, serviceRequestId: request.id, productName: request.serviceName });
}

/** Paid before the visit and not confirmed yet: the work cannot begin (as the rules say). */
export const waitsForPayment = (r: ServiceRequest): boolean => r.paymentTiming === 'before' && r.paymentStatus !== 'confirmed';

/** Still needs the company: open, or done with a payment that is not settled. */
export const needsWork = (r: ServiceRequest): boolean =>
  r.status === 'pending' || r.status === 'accepted' || r.status === 'in_progress' ||
  (r.status === 'completed' && r.agreedPrice !== null && r.paymentStatus !== 'confirmed');

export interface Agreement {
  price: number;
  timing: 'before' | 'after';
  visit: VisitSlot | null;
  technician: { id: string; name: string } | null;
}

/**
 * Saves what was agreed and tells the customer in the request's chat (which
 * reaches their phone), and the technician when they are new to it. Returns
 * whether the customer was told; the agreement itself is saved first.
 */
export async function saveAgreement(r: ServiceRequest, a: Agreement, senderName: string): Promise<boolean> {
  const changes: Record<string, unknown> = {};
  if (a.price !== r.agreedPrice) changes.agreedPrice = a.price;
  if (a.timing !== r.paymentTiming) changes.paymentTiming = a.timing;
  if (a.visit && !sameSlot(a.visit, r.visit)) changes.visit = { date: a.visit.date, period: a.visit.period };
  const newTechnician = a.technician && a.technician.id !== r.technicianId ? a.technician : null;
  if (newTechnician) {
    changes.technicianId = newTechnician.id;
    changes.technicianName = newTechnician.name;
  }
  if (Object.keys(changes).length === 0) return true;
  await updateDoc(doc(db, 'service_requests', r.id), { ...changes, updatedAt: serverTimestamp() });
  const lines = [t('تفاصيل طلبك «{0}»:', r.serviceName)];
  if ('agreedPrice' in changes || 'paymentTiming' in changes)
    lines.push(a.timing === 'before' ? t('السعر: {0} جنيه، والدفع قبل الزيارة.', money(a.price)) : t('السعر: {0} جنيه، والدفع بعد إكمال العمل.', money(a.price)));
  if ('visit' in changes && a.visit) lines.push(t('موعد الزيارة: {0}.', visitLabel(a.visit)));
  if (newTechnician) lines.push(t('الفني: {0}.', newTechnician.name));
  if (newTechnician) {
    await sendNotice({ type: 'technician_assigned', recipientType: 'technician', recipientId: newTechnician.id, serviceRequestId: r.id, productName: r.serviceName });
  }
  return sendChatMessage(r.id, lines.join('\n'), senderName);
}

/** Confirms the receipt, or refuses it so the customer can send another, and tells the customer. */
export async function answerPayment(r: ServiceRequest, ok: boolean, senderName: string): Promise<boolean> {
  await updateDoc(doc(db, 'service_requests', r.id), { paymentStatus: ok ? 'confirmed' : 'rejected', updatedAt: serverTimestamp() });
  if (ok && r.technicianId && r.status === 'accepted') {
    await sendNotice({ type: 'job_ready', recipientType: 'technician', recipientId: r.technicianId, serviceRequestId: r.id, productName: r.serviceName });
  }
  return sendChatMessage(
    r.id,
    ok ? t('تم تأكيد دفع طلبك «{0}». شكرًا لك.', r.serviceName) : t('لم نستطع تأكيد إيصال طلبك «{0}». راجع التحويل وأرسل إيصالًا جديدًا من صفحة الطلب.', r.serviceName),
    senderName,
  );
}

export { deleteField };
