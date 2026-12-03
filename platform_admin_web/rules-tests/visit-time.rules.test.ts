/*
 * The technician's visit time on an installation order (2026-11-28): the
 * customer may suggest a day and a part of it with the order
 * (preferredVisit); the company fixes the real one (visit), only for an
 * installation and while the order is open. Nobody else sets it.
 * Local emulator only (npm run test:rules).
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, serverTimestamp, setDoc, Timestamp, updateDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';
import { placeOrder } from './support/checkout';

let env: RulesTestEnvironment;

beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-sudan-rules',
    firestore: {
      rules: readFileSync(
        process.env.RULES_FILE ?? fileURLToPath(new URL('../../firestore.rules', import.meta.url)),
        'utf8',
      ),
    },
  });
});
afterAll(async () => {
  await env?.cleanup();
});

const PRICE = 100000;
const INSTALLATION = 5000;
const as = (uid: string) => env.authenticatedContext(uid, { email: `${uid}@x.test`, email_verified: true }).firestore();
const SLOT = { date: '2026-12-01', period: 'morning' };

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const now = Timestamp.now();
    const user = (id: string, role: string, extra: Record<string, unknown> = {}) =>
      setDoc(doc(db, 'users', id), { id, fullName: id, email: `${id}@x.test`, role, isActive: true, createdAt: now, ...extra });
    await user('cust1', 'customer', { fullName: 'Customer One', cityId: 'khartoum' });
    await user('ca1', 'company_admin', { companyId: 'c1' });
    await user('ca2', 'company_admin', { companyId: 'c2' });
    await user('tech1', 'technician', { companyId: 'c1' });
    await setDoc(doc(db, 'companies/c1'), { id: 'c1', name: 'Alpha Tech', status: 'active', rating: 0, reviewCount: 0 });
    await setDoc(doc(db, 'technicians/tech1'), {
      id: 'tech1', uid: 'tech1', companyId: 'c1', fullName: 'Name tech1', phone: '0911111111',
      email: 'tech1@x.test', isActive: true, createdAt: now, updatedAt: now,
    });
    await setDoc(doc(db, 'products/p1'), {
      id: 'p1', companyId: 'c1', companyName: 'Alpha Tech', name: 'Router', imageUrl: '', price: PRICE,
      currency: 'SDG', stockCount: 50, inStock: true, description: 'd', specifications: {},
      isDeliveryAvailable: true, isInstallationAvailable: true, installationPrice: INSTALLATION,
      createdAt: now, updatedAt: now,
    });
    const stored = (id: string, extra: Record<string, unknown>) =>
      setDoc(doc(db, 'orders', id), {
        id, customerId: 'cust1', companyId: 'c1', companyName: 'Alpha Tech', productId: 'p1', productName: 'Router',
        quantity: 1, unitPrice: PRICE, productSubtotal: PRICE, installationSelected: true, installationFee: INSTALLATION,
        deliveryFee: 0, totalAmount: PRICE + INSTALLATION, deliveryAddress: 'Street', contactPhone: '+249911111111',
        deliveryMethod: 'delivery', customerName: 'Customer One', paymentStatus: 'confirmed', orderStatus: 'processing',
        technicianId: 'tech1', technicianName: 'Name tech1', stockReserved: true, createdAt: now, updatedAt: now,
        ...extra,
      });
    await stored('o1', {});
    await stored('o_plain', { installationSelected: false, installationFee: 0, totalAmount: PRICE, technicianId: null, technicianName: null });
    await stored('o_done', { orderStatus: 'completed' });
  });
});

const newOrder = (id: string, extra: Record<string, unknown> = {}) => {
  const installation = extra.installationSelected !== false;
  const fee = installation ? INSTALLATION : 0;
  return {
    id, customerId: 'cust1', companyId: 'c1', companyName: 'Alpha Tech', productId: 'p1', productName: 'Router',
    quantity: 1, unitPrice: PRICE, productSubtotal: PRICE, installationSelected: installation, installationFee: fee,
    deliveryFee: 0, totalAmount: PRICE + fee, deliveryAddress: 'Street 15, Khartoum', contactPhone: '+249912345678',
    deliveryMethod: 'delivery', deliveryCityId: 'khartoum', customerName: 'Customer One',
    paymentStatus: 'pending_verification', orderStatus: 'processing', stockReserved: false, receiptFileName: 'receipt.jpg',
    createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
    ...extra,
  };
};
const place = (data: Record<string, unknown>) => placeOrder(as('cust1'), 'cust1', data, { chat: true });
const setVisit = (uid: string, id: string, visit: unknown) =>
  updateDoc(doc(as(uid), 'orders', id), { visit, updatedAt: serverTimestamp() });

describe('the customer suggests a visit time for the order', () => {
  const suggest = (uid: string, id: string, preferredVisit: unknown) =>
    updateDoc(doc(as(uid), 'orders', id), { preferredVisit, updatedAt: serverTimestamp() });

  it('just after placing it (its own write: the order itself is near the expression limit)', async () => {
    await assertSucceeds(place(newOrder('hmrvlrj3v1')));
    await assertSucceeds(suggest('cust1', 'hmrvlrj3v1', SLOT));
    await assertSucceeds(suggest('cust1', 'hmrvlrj3v1', { date: '2026-12-03', period: 'afternoon' }));
  });

  it('never inside the order itself', async () => {
    await assertFails(place(newOrder('hmrvlrj3v1', { preferredVisit: SLOT })));
  });

  it('only for an installation, while open, before the company fixes the time', async () => {
    await assertFails(suggest('cust1', 'o_plain', SLOT));
    await assertFails(suggest('cust1', 'o_done', SLOT));
    await assertSucceeds(setVisit('ca1', 'o1', SLOT));
    await assertFails(suggest('cust1', 'o1', SLOT));
  });

  it('only a real day and one of the three parts', async () => {
    await assertSucceeds(place(newOrder('hmrvlrj3v1')));
    for (const bad of [
      { date: 'tomorrow', period: 'morning' },
      { date: '2026-12-01', period: 'night' },
      { date: '2026-12-01', period: 'morning', note: 'x' },
      '2026-12-01 morning',
    ]) {
      await assertFails(suggest('cust1', 'hmrvlrj3v1', bad));
    }
  });

  it("only the order's own customer", async () => {
    await assertFails(suggest('ca1', 'o_plain', SLOT));
    await assertFails(suggest('tech1', 'o1', SLOT));
  });
});

describe('the company fixes the visit time', () => {
  it('on its installation order while it is open, and changes it', async () => {
    await assertSucceeds(setVisit('ca1', 'o1', SLOT));
    await assertSucceeds(setVisit('ca1', 'o1', { date: '2026-12-02', period: 'evening' }));
  });

  it('together with the technician', async () => {
    await assertSucceeds(
      updateDoc(doc(as('ca1'), 'orders', 'o1'), {
        technicianId: 'tech1', technicianName: 'Name tech1', visit: SLOT, updatedAt: serverTimestamp(),
      }),
    );
  });

  it('not on an order without an installation, nor a finished one', async () => {
    await assertFails(setVisit('ca1', 'o_plain', SLOT));
    await assertFails(setVisit('ca1', 'o_done', SLOT));
  });

  it('not in another shape', async () => {
    await assertFails(setVisit('ca1', 'o1', { date: '2026-12-01', period: 'night' }));
    await assertFails(setVisit('ca1', 'o1', '2026-12-01'));
  });

  it('nobody else sets it: another company, the customer, the technician', async () => {
    await assertFails(setVisit('ca2', 'o1', SLOT));
    await assertFails(setVisit('cust1', 'o1', SLOT));
    await assertFails(setVisit('tech1', 'o1', SLOT));
  });
});
