/*
 * A service request's agreement (price, when it is paid, visit, technician),
 * its payment, its technician's steps and its customer-technician
 * conversation. Local emulator only; every user is a fake identity.
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { assertFails, assertSucceeds, initializeTestEnvironment, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { Bytes, collection, doc, getDoc, getDocs, query, serverTimestamp, setDoc, updateDoc, where, writeBatch, type Firestore } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';

let env: RulesTestEnvironment;
const now = new Date();
const VISIT = { date: '2026-12-20', period: 'morning' };

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-sudan-rules',
    firestore: { rules: readFileSync(process.env.RULES_FILE ?? fileURLToPath(new URL('../../firestore.rules', import.meta.url)), 'utf8') },
  });
});
afterAll(async () => { await env?.cleanup(); });

const as = (uid: string) => env.authenticatedContext(uid, { email: `${uid}@x.test` }).firestore() as unknown as Firestore;
const put = (path: string, data: Record<string, unknown>) =>
  env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data, { merge: true }));

beforeEach(async () => {
  await env.clearFirestore();
  const users: [string, string, string?][] = [['cust1', 'customer'], ['cust2', 'customer'], ['ca1', 'company_admin', 'c1'], ['ca2', 'company_admin', 'c2'], ['tech1', 'technician', 'c1'], ['tech2', 'technician', 'c1'], ['tech9', 'technician', 'c2']];
  for (const [id, role, companyId] of users) {
    await put(`users/${id}`, { id, fullName: id, email: `${id}@x.test`, role, isActive: true, createdAt: now, ...(companyId ? { companyId } : {}) });
    if (role === 'technician') await put(`technicians/${id}`, { id, uid: id, companyId, fullName: `Name ${id}`, phone: '09', email: `${id}@x.test`, isActive: true, createdAt: now });
  }
  for (const id of ['c1', 'c2']) await put(`companies/${id}`, { name: id, status: 'active' });
  await put('service_requests/r1', { id: 'r1', customerId: 'cust1', customerName: 'cust1', companyId: 'c1', companyName: 'c1', companyServiceId: 'l', serviceId: 's', serviceName: 'Cameras', details: 'd', address: 'a', contactPhone: '09', status: 'accepted', createdAt: now, updatedAt: now });
});

const req = (db: Firestore) => doc(db, 'service_requests/r1');
const change = (uid: string, data: Record<string, unknown>) => updateDoc(req(as(uid)), { ...data, updatedAt: serverTimestamp() });
const AGREED = { agreedPrice: 50000, paymentTiming: 'before', visit: VISIT, technicianId: 'tech1', technicianName: 'Name tech1' };
const receipt = (over: Record<string, unknown> = {}) => ({ requestId: 'r1', customerId: 'cust1', companyId: 'c1', fileName: 'r.jpg', contentType: 'image/jpeg', image: Bytes.fromUint8Array(new Uint8Array([1, 2, 3])), sizeBytes: 3, width: 10, height: 10, createdAt: serverTimestamp(), ...over });
const pay = (uid: string, over: Record<string, unknown> = {}) => {
  const db = as(uid);
  const b = writeBatch(db);
  b.set(doc(db, 'service_receipts/r1'), receipt(over));
  b.update(req(db), { paymentStatus: 'submitted', updatedAt: serverTimestamp() });
  return b.commit();
};

describe('agreement', () => {
  it('is the company\'s, on an accepted request, with its own active technician', async () => {
    await assertSucceeds(change('ca1', AGREED));
    await assertSucceeds(change('ca1', { agreedPrice: 60000 }));
    for (const uid of ['ca2', 'cust1', 'tech1']) await assertFails(change(uid, { agreedPrice: 1 }));
    await assertFails(change('ca1', { agreedPrice: 0 }));
    await assertFails(change('ca1', { paymentTiming: 'never' }));
    await assertFails(change('ca1', { visit: { date: 'x', period: 'morning' } }));
    await assertFails(change('ca1', { technicianId: 'tech9', technicianName: 'Name tech9' }));
    await assertFails(change('ca1', { technicianName: 'Someone else' }));
    await assertFails(change('ca1', { ...AGREED, paymentStatus: 'confirmed' }));
  });
  it('is closed once the work begins, and needs a price', async () => {
    await assertFails(change('ca1', { visit: VISIT }));
    await put('service_requests/r1', { ...AGREED, status: 'in_progress' });
    await assertFails(change('ca1', { agreedPrice: 1 }));
  });
  it('keeps the price once a receipt was sent, but the visit may move', async () => {
    await put('service_requests/r1', { ...AGREED, paymentStatus: 'submitted' });
    await assertFails(change('ca1', { agreedPrice: 1 }));
    await assertFails(change('ca1', { paymentTiming: 'after' }));
    await assertSucceeds(change('ca1', { visit: { date: '2026-12-21', period: 'evening' } }));
  });
});

describe('work', () => {
  it('the assigned technician reads, begins and finishes; nobody else', async () => {
    await put('service_requests/r1', { ...AGREED, paymentTiming: 'after' });
    await assertSucceeds(getDoc(req(as('tech1'))));
    await assertSucceeds(getDocs(query(collection(as('tech1'), 'service_requests'), where('technicianId', '==', 'tech1'))));
    await assertFails(getDoc(req(as('tech2'))));
    await assertFails(change('tech2', { status: 'in_progress' }));
    await assertFails(change('tech1', { status: 'completed' }));
    await assertSucceeds(change('tech1', { status: 'in_progress' }));
    await assertSucceeds(change('tech1', { status: 'completed' }));
    await assertFails(change('tech1', { agreedPrice: 5 }));
  });
  it('paid before: begins only once confirmed, for the company too', async () => {
    await put('service_requests/r1', AGREED);
    await assertFails(change('tech1', { status: 'in_progress' }));
    await assertFails(change('ca1', { status: 'in_progress' }));
    await put('service_requests/r1', { paymentStatus: 'confirmed' });
    await assertSucceeds(change('tech1', { status: 'in_progress' }));
  });
  it('an older request without an agreement still moves', async () => {
    await assertSucceeds(change('ca1', { status: 'in_progress' }));
    await assertSucceeds(change('ca1', { status: 'completed' }));
  });
  it('the customer withdraws until the work begins', async () => {
    await assertFails(change('cust2', { status: 'cancelled' }));
    await put('service_requests/r1', { status: 'in_progress' });
    await assertFails(change('cust1', { status: 'cancelled' }));
    await put('service_requests/r1', { ...AGREED, status: 'accepted' });
    await assertSucceeds(change('cust1', { status: 'cancelled' }));
  });
});

describe('payment', () => {
  it('before: sent, refused, sent again, confirmed', async () => {
    await assertFails(pay('cust1'));
    await put('service_requests/r1', AGREED);
    await assertFails(pay('cust2', { customerId: 'cust2' }));
    await assertFails(change('cust1', { paymentStatus: 'submitted' }));
    await assertFails(pay('cust1', { companyId: 'c2' }));
    await assertSucceeds(pay('cust1'));
    await assertFails(pay('cust1'));
    await assertFails(change('cust1', { paymentStatus: 'confirmed' }));
    await assertFails(change('tech1', { paymentStatus: 'confirmed' }));
    await assertFails(change('ca2', { paymentStatus: 'confirmed' }));
    await assertSucceeds(change('ca1', { paymentStatus: 'rejected' }));
    await assertSucceeds(pay('cust1', { fileName: 'second.jpg' }));
    await assertSucceeds(change('ca1', { paymentStatus: 'confirmed' }));
    await assertFails(pay('cust1'));
    await assertFails(change('ca1', { paymentStatus: 'rejected' }));
  });
  it('after: only once completed', async () => {
    await put('service_requests/r1', { ...AGREED, paymentTiming: 'after' });
    await assertFails(pay('cust1'));
    await put('service_requests/r1', { status: 'completed' });
    await assertSucceeds(pay('cust1'));
  });
  it('the receipt is the customer\'s and the company\'s only', async () => {
    await put('service_requests/r1', AGREED);
    await assertSucceeds(getDoc(doc(as('cust1'), 'service_receipts/r1')));
    await pay('cust1');
    const read = (uid: string) => getDoc(doc(as(uid), 'service_receipts/r1'));
    await assertSucceeds(read('cust1'));
    await assertSucceeds(read('ca1'));
    for (const uid of ['cust2', 'ca2', 'tech1']) await assertFails(read(uid));
  });
});

describe('conversation and notices', () => {
  const chatId = 'svc__r1__tech1';
  const write = (uid: string, role: string, id = chatId, message = `m${Math.random()}`.replace('.', ''), fresh = true) => {
    const db = as(uid);
    const b = writeBatch(db);
    const last = { lastMessageId: message, lastMessageText: 'hi', lastMessageAt: serverTimestamp(), lastMessageSenderRole: role, updatedAt: serverTimestamp(), [`${role}LastReadAt`]: serverTimestamp() };
    b.set(doc(db, `customerTechChats/${id}/messages/${message}`), { id: message, senderId: uid, senderRole: role, senderName: uid, text: 'hi', createdAt: serverTimestamp() });
    if (fresh) b.set(doc(db, `customerTechChats/${id}`), { id, orderId: id, serviceRequestId: 'r1', technicianId: id.split('__')[2], companyId: 'c1', customerId: 'cust1', productName: 'Cameras', createdAt: serverTimestamp(), ...last });
    else b.update(doc(db, `customerTechChats/${id}`), last);
    return b.commit();
  };
  beforeEach(() => put('service_requests/r1', AGREED));

  it('is for the customer and the assigned technician, while open', async () => {
    await assertFails(write('cust2', 'customer'));
    await assertFails(write('tech2', 'technician'));
    await assertFails(write('cust1', 'customer', 'svc__r1__tech2'));
    await assertSucceeds(write('cust1', 'customer'));
    await assertSucceeds(write('tech1', 'technician', chatId, 'a1', false));
    await assertSucceeds(getDocs(collection(as('tech1'), `customerTechChats/${chatId}/messages`)));
    await assertSucceeds(getDocs(query(collection(as('cust1'), 'customerTechChats'), where('customerId', '==', 'cust1'))));
    await assertFails(getDocs(collection(as('tech2'), `customerTechChats/${chatId}/messages`)));
    await put('service_requests/r1', { status: 'completed' });
    await assertFails(write('cust1', 'customer', chatId, 'a2', false));
  });
  it('a new technician reads nothing of the old one\'s, who loses it', async () => {
    await write('cust1', 'customer');
    await put('service_requests/r1', { technicianId: 'tech2', technicianName: 'Name tech2' });
    await assertFails(getDoc(doc(as('tech1'), `customerTechChats/${chatId}`)));
    await assertFails(getDoc(doc(as('tech2'), `customerTechChats/${chatId}`)));
    await assertFails(write('cust1', 'customer', chatId, 'a3', false));
    await assertSucceeds(write('cust1', 'customer', 'svc__r1__tech2'));
    await assertSucceeds(getDoc(doc(as('cust1'), `customerTechChats/${chatId}`)));
  });
  it('its parties see it empty before the first message, nobody else', async () => {
    for (const uid of ['cust1', 'tech1', 'ca1']) {
      await assertSucceeds(getDoc(doc(as(uid), `customerTechChats/${chatId}`)));
      await assertSucceeds(getDocs(collection(as(uid), `customerTechChats/${chatId}/messages`)));
    }
    for (const uid of ['cust2', 'tech2', 'ca2']) {
      await assertFails(getDoc(doc(as(uid), `customerTechChats/${chatId}`)));
      await assertFails(getDocs(collection(as(uid), `customerTechChats/${chatId}/messages`)));
    }
  });
  it('a blocked technician cannot write', async () => {
    await put('chat_blocks/cust1_tech1', { customerId: 'cust1', companyId: '', technicianId: 'tech1', byCustomer: true, byCompany: false, updatedAt: now });
    await assertFails(write('tech1', 'technician'));
  });
  it('notices follow who did what', async () => {
    const notice = (uid: string, recipientType: string, recipientId: string, type: string) => {
      const id = `r1_${type}${recipientType === 'technician' ? `_${recipientId}` : ''}`;
      return setDoc(doc(as(uid), 'notifications', id), { id, recipientType, recipientId, serviceRequestId: 'r1', type, productName: 'Cameras', isRead: false, createdAt: serverTimestamp(), senderId: uid });
    };
    await assertSucceeds(notice('ca1', 'technician', 'tech1', 'technician_assigned'));
    await assertFails(notice('ca1', 'technician', 'tech2', 'technician_assigned'));
    await assertSucceeds(notice('ca1', 'technician', 'tech1', 'job_ready'));
    await assertFails(notice('cust1', 'technician', 'tech1', 'job_cancelled'));
    await assertFails(notice('tech2', 'customer', 'cust1', 'service_request_in_progress'));
    await assertSucceeds(notice('tech1', 'customer', 'cust1', 'service_request_in_progress'));
    await assertSucceeds(notice('tech1', 'company_admin', 'c1', 'job_completed'));
    await put('service_requests/r1', { status: 'cancelled' });
    await assertSucceeds(notice('cust1', 'technician', 'tech1', 'job_cancelled'));
    expect((await getDoc(doc(as('cust1'), 'notifications/r1_service_request_in_progress'))).exists()).toBe(true);
  });
});
