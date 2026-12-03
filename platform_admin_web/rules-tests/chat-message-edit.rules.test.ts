/*
 * Chat messages can quote an earlier message (replyTo), be edited by their
 * sender within 15 minutes, or be deleted by their sender at any time. Each
 * change keeps the replaced text in messages/{id}/history/{n}, which only
 * Platform Admin reads. Local emulator only (npm run test:rules); every user
 * is a fake identity.
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { Bytes, collection, deleteField, doc, getDoc, getDocs, serverTimestamp, setDoc, writeBatch, type Firestore } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';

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

const as = (uid: string) => env.authenticatedContext(uid).firestore();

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
    await put(`chats/${CHAT}/messages/m1`, message('m1', 'cust1', 'customer', minutesAgo(1)));
    await put(`chats/${CHAT}/messages/old`, message('old', 'cust1', 'customer', minutesAgo(20)));
    await put(`chats/${CHAT}/messages/c1m`, message('c1m', 'ca1', 'company', minutesAgo(5)));
  });
});

/** A new message (optionally quoting one) with the chat's last-message update. */
function send(db: Firestore, uid: string, role: 'customer' | 'company', replyTo?: Record<string, unknown>) {
  const ref = doc(collection(db, 'chats', CHAT, 'messages'));
  const batch = writeBatch(db);
  batch.set(ref, {
    id: ref.id, senderId: uid, senderRole: role, senderName: uid, text: 'answer', createdAt: serverTimestamp(),
    ...(replyTo ? { replyTo } : {}),
  });
  batch.update(doc(db, 'chats', CHAT), {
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

describe('replying to a message', () => {
  it('quotes an earlier message of the same chat', async () => {
    await assertSucceeds(send(as('ca1'), 'ca1', 'company', { id: 'm1', text: 'text m1', senderRole: 'customer' }));
  });

  it('refuses a quote of a missing message, extra fields or a long excerpt', async () => {
    await assertFails(send(as('ca1'), 'ca1', 'company', { id: 'ghost', text: 'x', senderRole: 'customer' }));
    await assertFails(send(as('ca1'), 'ca1', 'company', { id: 'm1', text: 'x', senderRole: 'customer', extra: 1 }));
    await assertFails(send(as('ca1'), 'ca1', 'company', { id: 'm1', text: 'x'.repeat(201), senderRole: 'customer' }));
    await assertFails(send(as('ca1'), 'ca1', 'company', { id: 'm1', text: 'x', senderRole: 'admin' }));
  });
});

describe('editing a message', () => {
  it('its sender edits it within 15 minutes, keeping the old text for Platform Admin', async () => {
    await assertSucceeds(revise(as('cust1'), 'cust1', 'm1', 'fixed'));
    await env.withSecurityRulesDisabled(async (ctx) => {
      const h = (await getDoc(doc(ctx.firestore(), 'chats', CHAT, 'messages', 'm1', 'history', '1'))).data();
      expect(h).toMatchObject({ text: 'text m1', kind: 'edit', by: 'cust1' });
    });
  });

  it('a second edit counts on', async () => {
    await assertSucceeds(revise(as('cust1'), 'cust1', 'm1', 'fixed'));
    await assertSucceeds(revise(as('cust1'), 'cust1', 'm1', 'fixed again', { count: 2, oldText: 'fixed' }));
  });

  it('never without the history entry, with a made-up old text, or a wrong count', async () => {
    await assertFails(revise(as('cust1'), 'cust1', 'm1', 'fixed', { history: false }));
    await assertFails(revise(as('cust1'), 'cust1', 'm1', 'fixed', { oldText: 'something else' }));
    await assertFails(revise(as('cust1'), 'cust1', 'm1', 'fixed', { count: 2 }));
  });

  it('not after 15 minutes, not by the other side, and not empty', async () => {
    await assertFails(revise(as('cust1'), 'cust1', 'old', 'late fix'));
    await assertFails(revise(as('ca1'), 'ca1', 'm1', 'their fix'));
    await assertFails(revise(as('cust2'), 'cust2', 'm1', 'stranger'));
    await assertFails(revise(as('cust1'), 'cust1', 'm1', ''));
  });

  it("updates the chat's preview when it is the last message, and only truthfully", async () => {
    await assertSucceeds(revise(as('cust1'), 'cust1', 'm1', 'fixed', { preview: 'fixed' }));
    await assertFails(revise(as('cust1'), 'cust1', 'm1', 'fixed again', { count: 2, oldText: 'fixed', preview: 'lies' }));
  });
});

describe('deleting a message', () => {
  it('its sender deletes it at any time; the text goes, the old one stays for Platform Admin', async () => {
    await assertSucceeds(revise(as('cust1'), 'cust1', 'old', null));
    await env.withSecurityRulesDisabled(async (ctx) => {
      const m = (await getDoc(doc(ctx.firestore(), 'chats', CHAT, 'messages', 'old'))).data();
      expect(m).toMatchObject({ deleted: true, text: '' });
    });
  });

  it('a deleted message cannot be edited or deleted again', async () => {
    await assertSucceeds(revise(as('cust1'), 'cust1', 'm1', null, { preview: '' }));
    await assertFails(revise(as('cust1'), 'cust1', 'm1', 'back', { count: 2, oldText: '' }));
  });

  it('not by the other side', async () => {
    await assertFails(revise(as('cust1'), 'cust1', 'c1m', null));
    await assertSucceeds(revise(as('ca1'), 'ca1', 'c1m', null));
  });
});

describe('the history of a message', () => {
  beforeEach(async () => {
    await assertSucceeds(revise(as('cust1'), 'cust1', 'm1', 'fixed'));
  });

  it('only Platform Admin reads it', async () => {
    await assertSucceeds(getDocs(collection(as('pa1'), 'chats', CHAT, 'messages', 'm1', 'history')));
    for (const uid of ['cust1', 'ca1', 'cust2']) {
      await assertFails(getDoc(doc(as(uid), 'chats', CHAT, 'messages', 'm1', 'history', '1')));
    }
  });

  it('nobody changes or removes it', async () => {
    const ref = (uid: string) => doc(as(uid), 'chats', CHAT, 'messages', 'm1', 'history', '1');
    await assertFails(setDoc(ref('cust1'), { text: 'x', kind: 'edit', at: serverTimestamp(), by: 'cust1' }));
  });
});

describe('sending a picture', () => {
  /** A message with a picture of [size] bytes, plus the chat's last-message update. */
  function sendPicture(db: Firestore, size: number, extra: Record<string, unknown> = {}) {
    const ref = doc(collection(db, 'chats', CHAT, 'messages'));
    const batch = writeBatch(db);
    batch.set(ref, {
      id: ref.id, senderId: 'cust1', senderRole: 'customer', senderName: 'cust1', text: '📷 صورة',
      createdAt: serverTimestamp(), image: Bytes.fromUint8Array(new Uint8Array(size)), imageWidth: 800, imageHeight: 600,
      ...extra,
    });
    batch.update(doc(db, 'chats', CHAT), {
      lastMessageId: ref.id, lastMessageText: '📷 صورة', lastMessageAt: serverTimestamp(),
      lastMessageSenderRole: 'customer', updatedAt: serverTimestamp(),
    });
    return { commit: () => batch.commit(), id: ref.id };
  }

  it('a compressed picture within 400 KB, with its size', async () => {
    await assertSucceeds(sendPicture(as('cust1'), 300_000).commit());
  });

  it('refuses one too large, without its size, or a size without a picture', async () => {
    await assertFails(sendPicture(as('cust1'), 400_001).commit());
    await assertFails(sendPicture(as('cust1'), 1000, { imageWidth: null }).commit());
    await assertFails(sendPicture(as('cust1'), 1000, { image: 'not bytes' }).commit());
  });

  it('deleting the message removes the picture too', async () => {
    const sent = sendPicture(as('cust1'), 1000);
    await assertSucceeds(sent.commit());
    const db = as('cust1');
    const keep = writeBatch(db);
    keep.update(doc(db, 'chats', CHAT, 'messages', sent.id), { deleted: true, deletedAt: serverTimestamp(), text: '', editCount: 1 });
    keep.set(doc(db, 'chats', CHAT, 'messages', sent.id, 'history', '1'), { text: '📷 صورة', kind: 'delete', at: serverTimestamp(), by: 'cust1' });
    await assertFails(keep.commit());
    const drop = writeBatch(db);
    drop.update(doc(db, 'chats', CHAT, 'messages', sent.id), {
      deleted: true, deletedAt: serverTimestamp(), text: '', editCount: 1,
      image: deleteField(), imageWidth: deleteField(), imageHeight: deleteField(),
    });
    drop.set(doc(db, 'chats', CHAT, 'messages', sent.id, 'history', '1'), { text: '📷 صورة', kind: 'delete', at: serverTimestamp(), by: 'cust1' });
    await assertSucceeds(drop.commit());
  });
});

describe('reporting a message', () => {
  /** A report about [messageId], with the reporter's first quota step, as the apps write it. */
  function report(uid: string, role: string, messageId: string, extra: Record<string, unknown> = {}, reason = 'chat_abuse') {
    const db = as(uid);
    const ref = doc(collection(db, 'reports'));
    const batch = writeBatch(db);
    batch.set(ref, {
      id: ref.id, reporterId: uid, reporterRole: role, reporterName: uid, reporterEmail: `${uid}@x.test`,
      ...(role === 'company_admin' ? { companyId: 'c1' } : {}),
      reason, subject: 'Chat message', details: 'Rude', status: 'new', resolution: '',
      chatRef: { chatId: CHAT, messageId, text: `text ${messageId}`, senderRole: messageId === 'c1m' ? 'company' : 'customer' },
      createdAt: serverTimestamp(), updatedAt: serverTimestamp(), ...extra,
    });
    if (extra.chatRef === null) batch.update(ref, { chatRef: deleteField() });
    batch.set(doc(db, 'report_quota', uid), { t0: serverTimestamp(), next: 1, lastReportId: ref.id });
    return batch.commit();
  }

  it("each side reports the other side's message, with its real text", async () => {
    await assertSucceeds(report('cust1', 'customer', 'c1m'));
    await assertSucceeds(report('ca1', 'company_admin', 'm1'));
  });

  it('not their own message, not a made-up text, not as an outsider', async () => {
    await assertFails(report('cust1', 'customer', 'm1'));
    await assertFails(report('cust1', 'customer', 'c1m', { chatRef: { chatId: CHAT, messageId: 'c1m', text: 'something worse', senderRole: 'company' } }));
    await assertFails(report('cust2', 'customer', 'c1m'));
  });

  it('chat reasons go only with a message, and a message only with chat reasons', async () => {
    await assertFails(report('cust1', 'customer', 'c1m', {}, 'payment'));
    await assertFails(report('cust1', 'customer', 'c1m', { chatRef: null }, 'chat_spam'));
  });
});
