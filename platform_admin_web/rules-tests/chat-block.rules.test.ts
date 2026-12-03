/*
 * Blocking in conversations (chat_blocks): the customer blocks a company or a
 * technician, a company blocks a customer (except in the conversation of an open
 * order or service request), and messages of the customer-technician
 * conversation can be reported. Local emulator only; every user is a fake identity.
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, updateDoc, writeBatch, type Firestore } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';

let env: RulesTestEnvironment;
const now = new Date();
const minutesAgo = (m: number) => new Date(now.getTime() - m * 60_000);
const CHAT = 'cust1_company_c1';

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

const as = (uid: string) => env.authenticatedContext(uid, { email: `${uid}@x.test` }).firestore();

const message = (id: string, senderId: string, role: 'customer' | 'company', createdAt: Date, text = `text ${id}`) => ({
  id,
  senderId,
  senderRole: role,
  senderName: senderId,
  text,
  createdAt,
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const put = (path: string, data: Record<string, unknown>) => setDoc(doc(db, path), data);
    for (const [id, role, extra] of [
      ['cust1', 'customer', {}],
      ['cust2', 'customer', {}],
      ['ca1', 'company_admin', { companyId: 'c1' }],
      ['ca2', 'company_admin', { companyId: 'c2' }],
      ['tech1', 'technician', { companyId: 'c1' }],
      ['tech2', 'technician', { companyId: 'c1' }],
      ['pa1', 'platform_admin', {}],
    ] as const) {
      await put(`users/${id}`, { id, fullName: id, email: `${id}@x.test`, role, isActive: true, createdAt: now, ...extra });
    }
    await put('companies/c1', { name: 'Company c1', status: 'active', rating: 0, reviewCount: 0, createdAt: now });
    await put(`chats/${CHAT}`, {
      id: CHAT, serviceRequestId: null, orderId: null, customerId: 'cust1', companyId: 'c1',
      customerName: 'cust1', companyName: 'Company c1', serviceName: '', productName: '',
      createdAt: minutesAgo(60), updatedAt: minutesAgo(1),
      lastMessageId: 'm1', lastMessageText: 'text m1', lastMessageAt: minutesAgo(1), lastMessageSenderRole: 'customer',
    });
    for (const id of ['tech1', 'tech2']) {
      await put(`technicians/${id}`, { id, uid: id, companyId: 'c1', fullName: id, phone: '0', email: `${id}@x.test`, isActive: true, createdAt: now, updatedAt: now });
    }
    await put('orders/o1', { id: 'o1', customerId: 'cust1', companyId: 'c1', productName: 'Router', orderStatus: 'processing', technicianId: 'tech1' });
    await put('service_requests/s1', { id: 's1', customerId: 'cust1', companyId: 'c1', status: 'accepted' });
    for (const [id, over] of [['o1', { orderId: 'o1' }], ['s1', { serviceRequestId: 's1' }]] as const) {
      await put(`chats/${id}`, {
        id, serviceRequestId: null, orderId: null, customerId: 'cust1', companyId: 'c1', customerName: 'cust1',
        companyName: 'Company c1', serviceName: '', productName: '', createdAt: minutesAgo(60), updatedAt: minutesAgo(1), ...over,
      });
    }
    await put('customerTechChats/o1', { id: 'o1', orderId: 'o1', companyId: 'c1', customerId: 'cust1', productName: 'Router', createdAt: now, updatedAt: now, lastMessageId: 't1', lastMessageText: 'rude', lastMessageAt: now, lastMessageSenderRole: 'technician' });
    await put('customerTechChats/o1/messages/t1', { id: 't1', senderId: 'tech1', senderRole: 'technician', senderName: 'tech1', text: 'rude', createdAt: now });
    await put('customerTechChats/o1/messages/k1', { id: 'k1', senderId: 'cust1', senderRole: 'customer', senderName: 'cust1', text: 'ruder', createdAt: now });
    await put(`chats/${CHAT}/messages/m1`, message('m1', 'cust1', 'customer', minutesAgo(1)));
    await put(`chats/${CHAT}/messages/old`, message('old', 'cust1', 'customer', minutesAgo(20)));
    await put(`chats/${CHAT}/messages/c1m`, message('c1m', 'ca1', 'company', minutesAgo(5)));
  });
});

/** A new message (optionally quoting one) with the chat's last-message update. */
function send(db: Firestore, uid: string, role: 'customer' | 'company', chat = CHAT, replyTo?: Record<string, unknown>) {
  const ref = doc(collection(db, 'chats', chat, 'messages'));
  const batch = writeBatch(db);
  batch.set(ref, {
    id: ref.id, senderId: uid, senderRole: role, senderName: uid, text: 'answer', createdAt: serverTimestamp(),
    ...(replyTo ? { replyTo } : {}),
  });
  batch.update(doc(db, 'chats', chat), {
    lastMessageId: ref.id, lastMessageText: 'answer', lastMessageAt: serverTimestamp(),
    lastMessageSenderRole: role, updatedAt: serverTimestamp(),
  });
  return batch.commit();
}

/** An edit (text) or a deletion (null) with its history entry, and the preview when asked. */
function revise(
  db: Firestore,
  uid: string,
  id: string,
  text: string | null,
  opts: { count?: number; oldText?: string; history?: boolean; preview?: string } = {},
) {
  const count = opts.count ?? 1;
  const batch = writeBatch(db);
  const ref = doc(db, 'chats', CHAT, 'messages', id);
  batch.update(ref, text === null
    ? { deleted: true, deletedAt: serverTimestamp(), text: '', editCount: count }
    : { text, editedAt: serverTimestamp(), editCount: count });
  if (opts.history !== false) {
    batch.set(doc(db, 'chats', CHAT, 'messages', id, 'history', String(count)), {
      text: opts.oldText ?? `text ${id}`, kind: text === null ? 'delete' : 'edit', at: serverTimestamp(), by: uid,
    });
  }
  if (opts.preview !== undefined) batch.update(doc(db, 'chats', CHAT), { lastMessageText: opts.preview });
  return batch.commit();
}


const block = (uid: string, over: Record<string, unknown> = {}, id?: string) => {
  const data = { customerId: 'cust1', companyId: 'c1', technicianId: '', byCustomer: false, byCompany: false, updatedAt: serverTimestamp(), ...over };
  return setDoc(doc(as(uid), 'chat_blocks', id ?? `${data.customerId}_${data.companyId}${data.technicianId}`), data);
};
const order = (over: Record<string, unknown>) =>
  env.withSecurityRulesDisabled((ctx) => updateDoc(doc(ctx.firestore(), 'orders/o1'), over));
const request = (over: Record<string, unknown>) =>
  env.withSecurityRulesDisabled((ctx) => updateDoc(doc(ctx.firestore(), 'service_requests/s1'), over));
const techBlock = { companyId: '', technicianId: 'tech1', byCustomer: true };

function sendTech(uid: string, role: 'customer' | 'technician') {
  const db = as(uid);
  const ref = doc(collection(db, 'customerTechChats/o1/messages'));
  const batch = writeBatch(db);
  batch.set(ref, { id: ref.id, senderId: uid, senderRole: role, senderName: uid, text: 'hi', createdAt: serverTimestamp() });
  batch.update(doc(db, 'customerTechChats/o1'), {
    lastMessageId: ref.id, lastMessageText: 'hi', lastMessageAt: serverTimestamp(), lastMessageSenderRole: role,
    updatedAt: serverTimestamp(), [role === 'customer' ? 'customerLastReadAt' : 'technicianLastReadAt']: serverTimestamp(),
  });
  return batch.commit();
}

describe('customer blocks a company', () => {
  it('neither side sends any more, in any of their conversations, until it is undone', async () => {
    await assertSucceeds(block('cust1', { byCustomer: true }));
    for (const chat of [CHAT, 'o1', 's1']) {
      await assertFails(send(as('cust1'), 'cust1', 'customer', chat));
      await assertFails(send(as('ca1'), 'ca1', 'company', chat));
    }
    await assertSucceeds(getDocs(collection(as('cust1'), 'chats', CHAT, 'messages')));
    await assertSucceeds(block('cust1'));
    for (const chat of [CHAT, 'o1', 's1']) {
      await assertSucceeds(send(as('cust1'), 'cust1', 'customer', chat));
      await assertSucceeds(send(as('ca1'), 'ca1', 'company', chat));
    }
  });

  it('a blocked side may take a message back but not rewrite one', async () => {
    await block('cust1', { byCustomer: true });
    await assertFails(revise(as('cust1'), 'cust1', 'm1', 'worse', { preview: 'worse' }));
    await assertFails(revise(as('ca1'), 'ca1', 'c1m', 'worse'));
    await assertSucceeds(revise(as('ca1'), 'ca1', 'c1m', null));
  });

  it('the company cannot undo it, and nobody else writes it', async () => {
    await block('cust1', { byCustomer: true });
    await assertFails(block('ca1', { byCustomer: false }));
    await assertFails(block('cust2', { byCustomer: true }));
    await assertFails(block('ca2', { byCompany: true }));
    await assertFails(block('pa1', { byCompany: true }));
    await assertFails(block('cust1', { byCustomer: true, byCompany: true }));
    await assertFails(block('cust1', { byCustomer: true }, 'cust1_c2'));
    await assertFails(block('cust1', { byCustomer: true, technicianId: 'tech1' }));
    await assertFails(deleteDoc(doc(as('cust1'), 'chat_blocks/cust1_c1')));
  });

  it('only the two sides read it', async () => {
    await assertSucceeds(getDoc(doc(as('cust2'), 'chat_blocks/none')));
    await block('cust1', { byCustomer: true });
    await assertSucceeds(getDoc(doc(as('cust1'), 'chat_blocks/cust1_c1')));
    await assertSucceeds(getDoc(doc(as('ca1'), 'chat_blocks/cust1_c1')));
    for (const uid of ['cust2', 'ca2', 'tech1']) await assertFails(getDoc(doc(as(uid), 'chat_blocks/cust1_c1')));
  });
});

describe('company blocks a customer', () => {
  it('closes the conversations, except of work that is still open', async () => {
    await assertSucceeds(block('ca1', { byCompany: true }));
    await assertFails(send(as('cust1'), 'cust1', 'customer'));
    await assertFails(send(as('ca1'), 'ca1', 'company'));
    for (const chat of ['o1', 's1']) {
      await assertSucceeds(send(as('cust1'), 'cust1', 'customer', chat));
      await assertSucceeds(send(as('ca1'), 'ca1', 'company', chat));
    }
    await order({ orderStatus: 'completed' });
    await request({ status: 'cancelled' });
    for (const chat of ['o1', 's1']) {
      await assertFails(send(as('cust1'), 'cust1', 'customer', chat));
      await assertFails(send(as('ca1'), 'ca1', 'company', chat));
    }
    await assertSucceeds(block('ca1'));
    await assertSucceeds(send(as('cust1'), 'cust1', 'customer', 'o1'));
  });

  it('the customer cannot undo it; both may block at once', async () => {
    await block('ca1', { byCompany: true });
    await assertFails(block('cust1'));
    await assertSucceeds(block('cust1', { byCustomer: true, byCompany: true }));
    await assertFails(block('ca1', { byCompany: false }));
    await assertSucceeds(block('ca1', { byCustomer: true, byCompany: false }));
    await assertFails(send(as('cust1'), 'cust1', 'customer', 'o1'));
  });
});

describe('customer and technician', () => {
  it('a blocked technician is closed out; another one sent for the order is not', async () => {
    await assertSucceeds(block('cust1', techBlock));
    await assertFails(sendTech('cust1', 'customer'));
    await assertFails(sendTech('tech1', 'technician'));
    await assertSucceeds(getDoc(doc(as('tech1'), 'chat_blocks/cust1_tech1')));
    await assertFails(getDoc(doc(as('tech2'), 'chat_blocks/cust1_tech1')));
    await order({ technicianId: 'tech2' });
    await assertSucceeds(sendTech('tech2', 'technician'));
    await order({ technicianId: 'tech1' });
    await assertSucceeds(block('cust1', { ...techBlock, byCustomer: false }));
    await assertSucceeds(sendTech('tech1', 'technician'));
  });

  it('a technician and a company cannot write one', async () => {
    await assertFails(block('tech1', techBlock));
    await assertFails(block('ca1', { ...techBlock, byCustomer: false, byCompany: true }));
  });

  const report = (uid: string, role: string, ref: Record<string, unknown>) => {
    const db = as(uid);
    const batch = writeBatch(db);
    const r = doc(collection(db, 'reports'));
    batch.set(r, {
      id: r.id, reporterId: uid, reporterRole: role, reporterName: uid, reporterEmail: `${uid}@x.test`,
      ...(role === 'customer' ? {} : { companyId: 'c1' }),
      reason: 'chat_abuse', subject: 'Chat message', details: 'Rude', status: 'new', resolution: '',
      chatRef: { chatId: 'o1', ...ref }, createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
    });
    batch.set(doc(db, 'report_quota', uid), { t0: serverTimestamp(), next: 1, lastReportId: r.id });
    return batch.commit();
  };
  const technicians = { messageId: 't1', text: 'rude', senderRole: 'technician' };
  const customers = { messageId: 'k1', text: 'ruder', senderRole: 'customer' };

  it('each reports the other, with the real text', async () => {
    await assertSucceeds(report('cust1', 'customer', technicians));
    await assertSucceeds(report('tech1', 'technician', customers));
  });

  it('not their own, a made-up text, or an outsider', async () => {
    await assertFails(report('tech1', 'technician', technicians));
    await assertFails(report('cust1', 'customer', customers));
    await assertFails(report('cust1', 'customer', { ...technicians, text: 'worse' }));
    await assertFails(report('cust2', 'customer', technicians));
    await assertFails(report('tech2', 'technician', customers));
    await assertFails(report('ca1', 'company_admin', technicians));
  });
});
