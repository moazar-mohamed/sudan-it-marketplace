/*
 * A product may say its condition (new, used or refurbished; absent = new) and
 * its warranty in whole months (0-120; absent or 0 = none). Local emulator
 * only (npm run test:rules); every user is a fake identity.
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { doc, serverTimestamp, setDoc, updateDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';

let env: RulesTestEnvironment;
const now = new Date();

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

const as = (uid: string) => env.authenticatedContext(uid, { email_verified: true }).firestore();

const fields = (id: string, extra: Record<string, unknown> = {}) => ({
  id,
  companyId: 'c1',
  companyName: 'Company 1',
  name: `Product ${id}`,
  imageUrl: '',
  price: 100,
  currency: 'SDG',
  stockCount: 5,
  inStock: true,
  description: 'd',
  specifications: {},
  isDeliveryAvailable: true,
  isInstallationAvailable: false,
  installationPrice: null,
  ...extra,
});

const create = (id: string, extra: Record<string, unknown> = {}) =>
  setDoc(doc(as('ca1'), 'products', id), {
    ...fields(id, extra),
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });

const edit = (id: string, patch: Record<string, unknown>) =>
  updateDoc(doc(as('ca1'), 'products', id), { ...patch, updatedAt: serverTimestamp() });

const renameCompany = (name: string) =>
  env.withSecurityRulesDisabled((ctx) => updateDoc(doc(ctx.firestore(), 'companies', 'c1'), { name }));

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'users', 'ca1'), {
      id: 'ca1',
      fullName: 'Admin',
      email: 'ca1@x.test',
      role: 'company_admin',
      isActive: true,
      companyId: 'c1',
      createdAt: now,
    });
    await setDoc(doc(db, 'companies', 'c1'), { name: 'Company 1', status: 'active', rating: 0, reviewCount: 0, createdAt: now });
    await setDoc(doc(db, 'companies', 'c2'), { name: 'Trusted Company', status: 'active', rating: 0, reviewCount: 0, createdAt: now });
    await setDoc(doc(db, 'products', 'p1'), { ...fields('p1'), createdAt: now, updatedAt: now });
  });
});

describe('condition and warranty on a product', () => {
  it('a product may be new, used or refurbished, with a warranty in months', async () => {
    await assertSucceeds(create('n', { condition: 'new', warrantyMonths: 12 }));
    await assertSucceeds(create('u', { condition: 'used', warrantyMonths: 0 }));
    await assertSucceeds(create('r', { condition: 'refurbished', warrantyMonths: 120 }));
    await assertSucceeds(create('none'));
  });

  it('refuses another condition or a warranty out of range or not whole', async () => {
    await assertFails(create('x1', { condition: 'broken' }));
    await assertFails(create('x2', { warrantyMonths: -1 }));
    await assertFails(create('x3', { warrantyMonths: 121 }));
    await assertFails(create('x4', { warrantyMonths: 1.5 }));
    await assertFails(create('x5', { warrantyMonths: '12' }));
  });

  it('an edit can set or change them', async () => {
    await assertSucceeds(edit('p1', { condition: 'used', warrantyMonths: 3 }));
    await assertFails(edit('p1', { condition: 'like new' }));
  });
});
