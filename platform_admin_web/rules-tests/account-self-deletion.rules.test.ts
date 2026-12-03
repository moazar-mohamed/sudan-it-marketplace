/*
 * A customer deletes their own account, and what they left behind is wiped 90
 * days later from the panel. Local emulator only.
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { assertFails, assertSucceeds, initializeTestEnvironment, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { collection, deleteDoc, deleteField, doc, getDoc, getDocs, query, serverTimestamp, setDoc, updateDoc, where, writeBatch, type Firestore } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { accountsToWipe, wipeAccount, wipeDueAccounts } from '../src/data/wipeDeleted';

let env: RulesTestEnvironment;
beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-sudan-rules',
    firestore: { rules: readFileSync(process.env.RULES_FILE ?? fileURLToPath(new URL('../../firestore.rules', import.meta.url)), 'utf8') },
  });
});
afterAll(async () => { await env?.cleanup(); });

const as = (uid: string) => env.authenticatedContext(uid, { email_verified: true, email: `${uid}@x.test` }).firestore() as unknown as Firestore;
const put = (path: string, data: Record<string, unknown>) => env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), path), data));
async function read(path: string) {
  let value: Record<string, unknown> | undefined;
  await env.withSecurityRulesDisabled(async (c) => { value = (await getDoc(doc(c.firestore(), path))).data(); });
  return value;
}
const daysAgo = (n: number) => new Date(Date.now() - n * 86_400_000);
const now = new Date();

const order = (id: string, uid: string, extra = {}) => ({
  id, customerId: uid, companyId: 'c1', companyName: 'Co', productId: 'p1', productName: 'Router', quantity: 1, totalAmount: 100,
  customerName: 'Ahmed', contactPhone: '+249911', deliveryAddress: 'Street', deliveryLatitude: 15, deliveryLongitude: 32,
  receiptFileName: 'r.jpg', orderStatus: 'completed', paymentStatus: 'confirmed', createdAt: now, ...extra,
});

async function seedHistory(uid: string) {
  await put(`orders/o_${uid}`, order(`o_${uid}`, uid));
  await put(`order_receipts/o_${uid}`, { orderId: `o_${uid}`, customerId: uid, companyId: 'c1', fileName: 'r.jpg' });
  await put(`service_requests/s_${uid}`, { id: `s_${uid}`, customerId: uid, companyId: 'c1', serviceName: 'Setup', status: 'completed', customerName: 'Ahmed', contactPhone: '1', address: 'A', details: 'D', latitude: 1, longitude: 2, createdAt: now });
  await put(`chats/ch_${uid}`, { id: `ch_${uid}`, customerId: uid, companyId: 'c1', customerName: 'Ahmed' });
  await put(`chats/ch_${uid}/messages/m1`, { id: 'm1', senderId: uid, text: 'hello' });
  await put(`chats/ch_${uid}/messages/m1/history/1`, { text: 'old' });
  await put(`customerTechChats/o_${uid}`, { id: `o_${uid}`, orderId: `o_${uid}`, customerId: uid, companyId: 'c1' });
  await put(`customerTechChats/o_${uid}/messages/m1`, { id: 'm1', senderId: uid, text: 'hi' });
  await put(`reports/r_${uid}`, { id: `r_${uid}`, reporterId: uid, reporterName: 'Ahmed', status: 'new' });
  await put(`usage_days/2026-12-01_${uid}`, { day: '2026-12-01', userId: uid, role: 'customer' });
  await put(`chat_blocks/${uid}_c1`, { customerId: uid, companyId: 'c1', technicianId: '', byCustomer: true, byCompany: false });
  await put(`product_views/v_${uid}`, { userId: uid, productId: 'p1' });
  await put(`notifications/n_${uid}`, { id: `n_${uid}`, recipientType: 'customer', recipientId: uid });
}

beforeEach(async () => {
  await env.clearFirestore();
  const user = (id: string, role: string, extra = {}) => put(`users/${id}`, { id, fullName: id, email: `${id}@x.test`, role, isActive: true, createdAt: now, ...extra });
  await user('pa', 'platform_admin');
  await user('cust1', 'customer');
  await user('cust2', 'customer');
  await user('ca1', 'company_admin', { companyId: 'c1' });
  await user('tech1', 'technician', { companyId: 'c1' });
  await put('companies/c1', { name: 'Co', status: 'active', createdAt: now });
  await put('company_applications/cust1', { id: 'cust1', applicantId: 'cust1', phone: '+249911', status: 'pending' });
  await put('users/cust1/favorites/product_p1', { kind: 'product' });
});

const selfDelete = (uid: string, target = uid, withApplication = false) => {
  const db = as(uid);
  const batch = writeBatch(db);
  batch.set(doc(db, 'deleted_accounts', target), { id: target, deletedAt: serverTimestamp(), deletedBy: uid });
  batch.delete(doc(db, 'users', target));
  if (withApplication) batch.delete(doc(db, 'company_applications', target));
  return batch.commit();
};

describe('a customer deletes their own account', () => {
  it('with the record and their join request', async () => {
    await assertSucceeds(selfDelete('cust1', 'cust1', true));
    expect(await read('users/cust1')).toBeUndefined();
    expect(await read('company_applications/cust1')).toBeUndefined();
    expect(await read('deleted_accounts/cust1')).toMatchObject({ id: 'cust1', deletedBy: 'cust1' });
  });
  it('never another person, and nobody but a customer', async () => {
    await assertFails(selfDelete('cust2', 'cust1'));
    await assertFails(selfDelete('ca1'));
    await assertFails(selfDelete('tech1'));
    await assertFails(selfDelete('ca1', 'cust1'));
  });
  it('the record and the profile only together, with the server time', async () => {
    const db = as('cust1');
    await assertFails(deleteDoc(doc(db, 'users', 'cust1')));
    await assertFails(setDoc(doc(db, 'deleted_accounts', 'cust1'), { id: 'cust1', deletedAt: serverTimestamp(), deletedBy: 'cust1' }));
    await assertFails(deleteDoc(doc(db, 'company_applications', 'cust1')));
    const batch = writeBatch(db);
    batch.set(doc(db, 'deleted_accounts', 'cust1'), { id: 'cust1', deletedAt: daysAgo(100), deletedBy: 'cust1' });
    batch.delete(doc(db, 'users', 'cust1'));
    await assertFails(batch.commit());
  });
  it('cannot come back with a profile, change the record or delete twice', async () => {
    await selfDelete('cust1');
    await assertFails(setDoc(doc(as('cust1'), 'users', 'cust1'), { id: 'cust1', fullName: 'X', email: 'cust1@x.test', role: 'customer', isActive: true, createdAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(as('cust1'), 'deleted_accounts', 'cust1'), { wipedAt: serverTimestamp() }));
    await assertFails(deleteDoc(doc(as('cust1'), 'deleted_accounts', 'cust1')));
  });
  it('clears their favourites and notifications', async () => {
    await put('notifications/n1', { id: 'n1', recipientType: 'customer', recipientId: 'cust1' });
    await assertSucceeds(deleteDoc(doc(as('cust1'), 'users/cust1/favorites/product_p1')));
    await assertSucceeds(deleteDoc(doc(as('cust1'), 'notifications', 'n1')));
  });
  it('takes the name off their own reviews only, and changes nothing else', async () => {
    await put('orders/o1', order('o1', 'cust1'));
    await put('reviews/o1', { id: 'o1', sourceType: 'order', authorName: 'Ahmed', companyId: 'c1', stars: 5, comment: 'ok', hidden: false, createdAt: daysAgo(30), updatedAt: daysAgo(30) });
    await assertFails(updateDoc(doc(as('cust2'), 'reviews', 'o1'), { authorName: '' }));
    await assertFails(updateDoc(doc(as('cust1'), 'reviews', 'o1'), { authorName: 'Someone' }));
    await assertFails(updateDoc(doc(as('cust1'), 'reviews', 'o1'), { authorName: '', stars: 1 }));
    await assertSucceeds(updateDoc(doc(as('cust1'), 'reviews', 'o1'), { authorName: '' }));
  });
});

describe('the wipe', () => {
  const gone = async (uid: string, days: number) => {
    await env.withSecurityRulesDisabled((c) => deleteDoc(doc(c.firestore(), 'users', uid)));
    await put(`deleted_accounts/${uid}`, { id: uid, deletedAt: daysAgo(days), deletedBy: uid });
    await seedHistory(uid);
  };
  it('after 90 days removes the person and keeps the sale', async () => {
    await gone('cust1', 91);
    await seedHistory('cust2');
    await put('service_receipts/s_cust1', { requestId: 's_cust1', customerId: 'cust1', companyId: 'c1' });
    expect(await accountsToWipe(as('pa'))).toEqual(['cust1']);
    await wipeDueAccounts(as('pa'));
    const o = await read('orders/o_cust1');
    expect(o).toMatchObject({ customerName: '', contactPhone: '', deliveryAddress: '', productName: 'Router', totalAmount: 100 });
    for (const key of ['deliveryLatitude', 'deliveryLongitude', 'receiptFileName']) expect(o).not.toHaveProperty(key);
    expect(await read('service_requests/s_cust1')).toMatchObject({ customerName: '', contactPhone: '', address: '', details: '', serviceName: 'Setup' });
    for (const path of ['order_receipts/o_cust1', 'service_receipts/s_cust1', 'chats/ch_cust1', 'chats/ch_cust1/messages/m1', 'chats/ch_cust1/messages/m1/history/1', 'customerTechChats/o_cust1', 'customerTechChats/o_cust1/messages/m1', 'reports/r_cust1', 'usage_days/2026-12-01_cust1', 'product_views/v_cust1', 'chat_blocks/cust1_c1', 'notifications/n_cust1', 'company_applications/cust1']) {
      expect(await read(path), path).toBeUndefined();
    }
    expect(await read('deleted_accounts/cust1')).toHaveProperty('wipedAt');
    // Nobody else's.
    expect(await read('orders/o_cust2')).toMatchObject({ customerName: 'Ahmed' });
    expect(await read('chats/ch_cust2/messages/m1')).toBeDefined();
    expect(await read('usage_days/2026-12-01_cust2')).toBeDefined();
    expect(await read('product_views/v_cust2')).toBeDefined();
    expect(await read('chat_blocks/cust2_c1')).toBeDefined();
    expect(await accountsToWipe(as('pa'))).toEqual([]);
  });
  it('waits for an order that is still going', async () => {
    await gone('cust1', 91);
    await put('orders/open', order('open', 'cust1', { orderStatus: 'processing' }));
    expect(await wipeAccount(as('pa'), 'cust1')).toBe(false);
    expect(await read('orders/open')).toMatchObject({ customerName: 'Ahmed' });
    expect(await read('chats/ch_cust1')).toBeDefined();
    expect(await read('deleted_accounts/cust1')).not.toHaveProperty('wipedAt');
  });
  it('is refused before the 90 days, and the conversations stay private', async () => {
    await gone('cust1', 89);
    const db = as('pa');
    expect(await accountsToWipe(db)).toEqual([]);
    await assertFails(wipeAccount(db, 'cust1'));
    await assertFails(getDocs(query(collection(db, 'chats'), where('customerId', '==', 'cust1'))));
    await assertFails(getDocs(collection(db, 'chats/ch_cust1/messages')));
    await assertFails(deleteDoc(doc(db, 'chats/ch_cust1')));
    await assertFails(deleteDoc(doc(db, 'order_receipts/o_cust1')));
    await assertFails(deleteDoc(doc(db, 'reports/r_cust1')));
    await assertFails(deleteDoc(doc(db, 'usage_days/2026-12-01_cust1')));
    await assertFails(getDocs(query(collection(db, 'product_views'), where('userId', '==', 'cust1'))));
    await assertFails(deleteDoc(doc(db, 'product_views/v_cust1')));
    await assertFails(updateDoc(doc(db, 'deleted_accounts/cust1'), { wipedAt: serverTimestamp() }));
  });
  it('never touches a live account, and is nobody else\'s', async () => {
    await seedHistory('cust2');
    await assertFails(wipeAccount(as('pa'), 'cust2'));
    await assertFails(getDocs(query(collection(as('pa'), 'chats'), where('customerId', '==', 'cust2'))));
    await gone('cust1', 91);
    for (const uid of ['ca1', 'tech1', 'cust2']) {
      await assertFails(updateDoc(doc(as(uid), 'orders/o_cust1'), { customerName: '', contactPhone: '', deliveryAddress: '', deliveryLatitude: deleteField(), deliveryLongitude: deleteField(), receiptFileName: deleteField() }));
      await assertFails(deleteDoc(doc(as(uid), 'order_receipts/o_cust1')));
      await assertFails(deleteDoc(doc(as(uid), 'chats/ch_cust1')));
    }
  });
  it('changes nothing of the sale', async () => {
    await gone('cust1', 91);
    await assertFails(updateDoc(doc(as('pa'), 'orders/o_cust1'), { customerName: '', contactPhone: '', deliveryAddress: '', deliveryLatitude: deleteField(), deliveryLongitude: deleteField(), receiptFileName: deleteField(), totalAmount: 1 }));
    await assertFails(updateDoc(doc(as('pa'), 'orders/o_cust1'), { customerName: 'Someone else' }));
  });
});
