/*
 * A push from Platform Admin to every customer, every company, or both
 * (platform_broadcasts): written once by an active Platform Admin in their own
 * name, never changed or removed from the apps, read only by Platform Admin.
 * Plus the "platform announcements" push switch. Local emulator only
 * (npm run test:rules).
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';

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

const as = (uid: string) => env.authenticatedContext(uid).firestore();
const put = (path: string, data: Record<string, unknown>) =>
  env.withSecurityRulesDisabled((ctx) => setDoc(doc(ctx.firestore(), path), data));

beforeEach(async () => {
  await env.clearFirestore();
  const user = (id: string, role: string, extra: Record<string, unknown> = {}) =>
    put(`users/${id}`, { id, fullName: id, email: `${id}@x.test`, role, isActive: true, ...extra });
  await user('pa', 'platform_admin');
  await user('pa_off', 'platform_admin', { isActive: false });
  await user('cust1', 'customer');
  await user('ca1', 'company_admin', { companyId: 'c1' });
  await put('platform_broadcasts/old', {
    audience: 'all',
    titleAr: 'عرض',
    bodyAr: 'خصومات',
    titleEn: '',
    bodyEn: '',
    linkUrl: '',
    senderId: 'pa',
    senderName: 'Admin',
    createdAt: new Date('2026-11-01'),
  });
});

const broadcast = (extra: Record<string, unknown> = {}) => ({
  audience: 'customers',
  titleAr: 'عروض الجمعة',
  bodyAr: 'خصومات على الراوترات حتى الأحد.',
  titleEn: 'Friday offers',
  bodyEn: 'Router discounts until Sunday.',
  linkUrl: 'https://sictm.net/offers',
  senderId: 'pa',
  senderName: 'Admin',
  createdAt: serverTimestamp(),
  ...extra,
});

const create = (uid: string, data: Record<string, unknown>, id = 'b1') =>
  setDoc(doc(as(uid), 'platform_broadcasts', id), data);

describe('sending a broadcast', () => {
  it('an active Platform Admin writes one in their own name', async () => {
    await assertSucceeds(create('pa', broadcast()));
  });

  it('to every audience, with or without English and a link', async () => {
    await assertSucceeds(create('pa', broadcast({ audience: 'all', titleEn: '', bodyEn: '', linkUrl: '' }), 'b2'));
    await assertSucceeds(create('pa', broadcast({ audience: 'companies', linkUrl: 'https://company.sictm.net/' }), 'b3'));
    await assertSucceeds(create('pa', broadcast({ linkUrl: 'https://sictm.net' }), 'b4'));
  });

  it('nobody else may send one', async () => {
    await assertFails(create('cust1', broadcast({ senderId: 'cust1' })));
    await assertFails(create('ca1', broadcast({ senderId: 'ca1' })));
    await assertFails(create('pa_off', broadcast({ senderId: 'pa_off' })));
    await assertFails(setDoc(doc(env.unauthenticatedContext().firestore(), 'platform_broadcasts', 'b1'), broadcast()));
  });

  it('only in the sender\'s own name and at the server time', async () => {
    await assertFails(create('pa', broadcast({ senderId: 'someone' })));
    await assertFails(create('pa', broadcast({ createdAt: new Date('2026-01-01') })));
  });

  it('refuses an unknown audience, a missing Arabic text and long texts', async () => {
    await assertFails(create('pa', broadcast({ audience: 'technicians' })));
    await assertFails(create('pa', broadcast({ titleAr: '  ' })));
    await assertFails(create('pa', broadcast({ bodyAr: '' })));
    await assertFails(create('pa', broadcast({ titleAr: 'x'.repeat(66) })));
    await assertFails(create('pa', broadcast({ bodyEn: 'x'.repeat(241) })));
  });

  it('English is both texts or neither', async () => {
    await assertFails(create('pa', broadcast({ titleEn: 'Offers', bodyEn: '' })));
    await assertFails(create('pa', broadcast({ titleEn: '', bodyEn: 'Discounts' })));
  });

  it('a link leads only to the platform\'s own sites', async () => {
    await assertFails(create('pa', broadcast({ linkUrl: 'https://evil.example/sictm.net' })));
    await assertFails(create('pa', broadcast({ linkUrl: 'http://sictm.net/' })));
    await assertFails(create('pa', broadcast({ linkUrl: 'https://sictm.net.evil.example/' })));
    await assertFails(create('pa', broadcast({ linkUrl: 'javascript:alert(1)' })));
  });

  it('refuses fields the relay adds', async () => {
    await assertFails(create('pa', broadcast({ sentAt: serverTimestamp() })));
    await assertFails(create('pa', broadcast({ sent: 2 })));
  });
});

describe('the history', () => {
  it('Platform Admin reads it', async () => {
    await assertSucceeds(getDoc(doc(as('pa'), 'platform_broadcasts', 'old')));
    await assertSucceeds(getDocs(collection(as('pa'), 'platform_broadcasts')));
  });

  it('nobody else reads it', async () => {
    await assertFails(getDoc(doc(as('cust1'), 'platform_broadcasts', 'old')));
    await assertFails(getDocs(collection(as('ca1'), 'platform_broadcasts')));
    await assertFails(getDoc(doc(as('pa_off'), 'platform_broadcasts', 'old')));
  });

  it('a sent broadcast is never changed or removed from the apps', async () => {
    await assertFails(updateDoc(doc(as('pa'), 'platform_broadcasts', 'old'), { bodyAr: 'غير' }));
    await assertFails(deleteDoc(doc(as('pa'), 'platform_broadcasts', 'old')));
  });
});

describe('the "platform announcements" switch', () => {
  it('a customer and a company admin switch it off', async () => {
    await assertSucceeds(updateDoc(doc(as('cust1'), 'users', 'cust1'), { pushPrefs: { announcements: false } }));
    await assertSucceeds(updateDoc(doc(as('ca1'), 'users', 'ca1'), { pushPrefs: { platform: true, announcements: false } }));
  });

  it('only as yes or no', async () => {
    await assertFails(updateDoc(doc(as('cust1'), 'users', 'cust1'), { pushPrefs: { announcements: 'off' } }));
  });
});
