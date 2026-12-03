/*
 * No two companies share a name (company_names). Local emulator only.
 */
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { assertFails, assertSucceeds, initializeTestEnvironment, type RulesTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, updateDoc, writeBatch, type Firestore } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import { assertCompanyNameFree, claimCompanyName, claimMissingNames, companyNameKey } from '../src/data/companyNames';

let env: RulesTestEnvironment;
beforeAll(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-sudan-rules',
    firestore: { rules: readFileSync(process.env.RULES_FILE ?? fileURLToPath(new URL('../../firestore.rules', import.meta.url)), 'utf8') },
  });
});
afterAll(async () => { await env?.cleanup(); });

const as = (uid: string) => env.authenticatedContext(uid, { email_verified: true }).firestore() as unknown as Firestore;
const co = (name: string, extra: Record<string, unknown> = {}) => ({
  name, logoUrl: '', description: '', city: '', address: '', phone: '', pickupAddress: '', status: 'active', rating: 0, reviewCount: 0, createdAt: new Date(), ...extra,
});

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    const user = (id: string, role: string, extra = {}) => setDoc(doc(db, 'users', id), { id, fullName: id, email: id + '@x.test', role, isActive: true, createdAt: new Date(), ...extra });
    await user('admin', 'platform_admin');
    await user('ca1', 'company_admin', { companyId: 'c1' });
    await user('ca2', 'company_admin', { companyId: 'c2' });
    await user('cust', 'customer');
    await setDoc(doc(db, 'companies', 'c1'), co('Alpha Tech'));
    await setDoc(doc(db, 'companies', 'c2'), co('Beta'));
    await setDoc(doc(db, 'company_names', companyNameKey('Alpha Tech')), { companyId: 'c1' });
  });
});

const create = (id: string, name: string, claim = true, uid = 'admin') => {
  const db = as(uid);
  const batch = writeBatch(db);
  batch.set(doc(db, 'companies', id), { ...co(name), createdAt: serverTimestamp(), updatedAt: serverTimestamp() });
  if (claim) claimCompanyName(batch, db, name, id);
  return batch.commit();
};
const rename = (uid: string, id: string, name: string, claim = true) => {
  const db = as(uid);
  const batch = writeBatch(db);
  batch.update(doc(db, 'companies', id), { name, updatedAt: serverTimestamp() });
  if (claim) claimCompanyName(batch, db, name, id);
  return batch.commit();
};

describe('company names', () => {
  it('the key ignores case and extra spaces', () => {
    expect(companyNameKey('  Alpha \t TECH ')).toBe('n_alpha tech');
    expect(companyNameKey('A/B')).toBe('n_a-b');
  });
  it('a new company takes a free name, in Arabic too, with any spacing or a slash', async () => {
    await assertSucceeds(create('n1', 'Gamma'));
    await assertSucceeds(create('n2', 'شركة  النيل'));
    await assertSucceeds(create('n3', ' Delta / Sons '));
    await assertFails(create('n4', 'شركة النيل'));
  });
  it('a name in use, in any case or spacing, is refused', async () => {
    await assertFails(create('n1', 'Alpha Tech'));
    await assertFails(create('n1', ' alpha   TECH '));
    await assertFails(rename('ca2', 'c2', 'ALPHA tech'));
    await expect(assertCompanyNameFree(as('ca2'), 'alpha TECH', 'c2')).rejects.toThrow('company/name-taken');
    await assertCompanyNameFree(as('ca1'), 'alpha TECH', 'c1');
  });
  it('a company cannot be made or renamed without taking the name', async () => {
    await assertFails(create('n1', 'Gamma', false));
    await assertFails(rename('ca2', 'c2', 'Gamma', false));
  });
  it('a company renames itself, and its old name is free again', async () => {
    await assertSucceeds(rename('ca1', 'c1', 'Alpha Two'));
    await assertCompanyNameFree(as('ca2'), 'Alpha Tech', 'c2');
    await assertSucceeds(rename('ca2', 'c2', 'Alpha Tech'));
    await assertFails(rename('ca1', 'c1', 'Alpha Tech'));
  });
  it('a change of case only, and an edit that keeps the name', async () => {
    await assertSucceeds(rename('ca1', 'c1', 'ALPHA TECH'));
    await assertSucceeds(updateDoc(doc(as('ca2'), 'companies', 'c2'), { phone: '0911', updatedAt: serverTimestamp() }));
  });
  it('the name of a deleted company is free', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => { await deleteDoc(doc(ctx.firestore(), 'companies', 'c1')); });
    await assertCompanyNameFree(as('admin'), 'Alpha Tech', 'n1');
    await assertSucceeds(create('n1', 'Alpha Tech'));
  });
  it('the name of a company that is not active stays taken', async () => {
    await env.withSecurityRulesDisabled(async (ctx) => { await updateDoc(doc(ctx.firestore(), 'companies', 'c1'), { status: 'inactive' }); });
    await expect(assertCompanyNameFree(as('ca2'), 'Alpha Tech', 'c2')).rejects.toThrow('company/name-taken');
    await assertFails(rename('ca2', 'c2', 'Alpha Tech'));
  });
  it('nobody takes a name they do not carry, or for another company', async () => {
    await assertFails(setDoc(doc(as('ca2'), 'company_names', 'n_gamma'), { companyId: 'c2' }));
    await assertFails(setDoc(doc(as('ca2'), 'company_names', 'n_alpha tech'), { companyId: 'c2' }));
    await assertFails(setDoc(doc(as('ca1'), 'company_names', 'n_beta'), { companyId: 'c2' }));
    await assertFails(setDoc(doc(as('cust'), 'company_names', 'n_beta'), { companyId: 'c2' }));
    await assertFails(deleteDoc(doc(as('ca1'), 'company_names', 'n_alpha tech')));
    await assertFails(deleteDoc(doc(as('admin'), 'company_names', 'n_alpha tech')));
    await assertFails(setDoc(doc(as('ca2'), 'company_names', 'n_beta'), { companyId: 'c2', note: 'x' }));
    await assertSucceeds(setDoc(doc(as('ca2'), 'company_names', 'n_beta'), { companyId: 'c2' }));
    await assertFails(getDoc(doc(env.unauthenticatedContext().firestore(), 'company_names', 'n_beta')));
  });
  it('Platform Admin takes the names of the companies from before', async () => {
    await claimMissingNames(as('admin'), [
      { id: 'c1', name: 'Alpha Tech', createdAt: new Date(1) },
      { id: 'c2', name: 'Beta', createdAt: new Date(2) },
    ]);
    expect((await getDoc(doc(as('admin'), 'company_names', 'n_beta'))).data()).toEqual({ companyId: 'c2' });
    expect((await getDoc(doc(as('admin'), 'company_names', 'n_alpha tech'))).data()).toEqual({ companyId: 'c1' });
  });
  it('a rename changes nothing else', async () => {
    const db = as('ca2');
    const batch = writeBatch(db);
    batch.update(doc(db, 'companies', 'c2'), { name: 'Gamma', phone: '0911', updatedAt: serverTimestamp() });
    claimCompanyName(batch, db, 'Gamma', 'c2');
    await assertFails(batch.commit());
  });
  it('a rename, then the heaviest profile save', async () => {
    const points = [1, 2, 3, 4, 5].map((n) => ({ name: 'P' + n, address: 'S' + n, latitude: 15 + n / 100, longitude: 32 }));
    const db = as('ca2');
    await assertSucceeds(rename('ca2', 'c2', 'Beta New'));
    const batch = writeBatch(db);
    batch.update(doc(db, 'companies', 'c2'), { name: 'Beta New', description: 'd', phone: '0911', latitude: 15, longitude: 32, pickupPoints: points, pickupAddress: 'P1', updatedAt: serverTimestamp() });
    batch.set(doc(db, 'company_private', 'c2'), { companyId: 'c2', email: 'ca2@x.test', updatedAt: serverTimestamp() });
    await assertSucceeds(batch.commit());
  });
});
