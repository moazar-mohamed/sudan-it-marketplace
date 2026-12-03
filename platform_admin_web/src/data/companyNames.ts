import { collection, doc, getDoc, getDocs, setDoc, type Firestore, type WriteBatch } from 'firebase/firestore';

/*
 * No two companies share a name: company_names/{key} says which company has
 * it, and the rules want it taken in the same write as the company's name.
 */

/** As companyNameKey in firestore.rules: small letters, single spaces. */
export const companyNameKey = (name: string): string =>
  'n_' + name.replace(/[ \t\n\r\f\v]+/g, ' ').replace(/^ | $/g, '').toLowerCase().replaceAll('/', '-');

export class CompanyNameTakenError extends Error {
  readonly code = 'company/name-taken';
  constructor() {
    super('company/name-taken');
    this.name = 'CompanyNameTakenError';
  }
}

/** Throws when another company has the name now. (The rules decide; this says why beforehand.) */
export async function assertCompanyNameFree(db: Firestore, name: string, ownId: string): Promise<void> {
  const key = companyNameKey(name);
  const claim = await getDoc(doc(db, 'company_names', key));
  const holder = claim.data()?.companyId as string | undefined;
  if (!holder || holder === ownId) return;
  let current: unknown;
  try {
    const company = await getDoc(doc(db, 'companies', holder));
    if (!company.exists()) return; // the one who had it is gone
    current = company.data().name;
  } catch {
    throw new CompanyNameTakenError(); // not active, so not readable here, but still there
  }
  if (typeof current !== 'string' || companyNameKey(current) === key) throw new CompanyNameTakenError();
}

/** Takes the name in the same write as the company. */
export function claimCompanyName(batch: WriteBatch, db: Firestore, name: string, companyId: string): void {
  batch.set(doc(db, 'company_names', companyNameKey(name)), { companyId });
}

/** Takes the names of the companies made before names were kept (the oldest one keeps a shared name). */
export async function claimMissingNames(
  db: Firestore,
  companies: { id: string; name: string; createdAt: Date | null }[],
): Promise<void> {
  const taken = new Set((await getDocs(collection(db, 'company_names'))).docs.map((d) => d.id));
  const oldestFirst = [...companies].sort((a, b) => (a.createdAt?.getTime() ?? 0) - (b.createdAt?.getTime() ?? 0));
  for (const company of oldestFirst) {
    const key = companyNameKey(company.name);
    if (key === 'n_' || taken.has(key)) continue;
    taken.add(key);
    // One at a time: a company that cannot take its name does not stop the others.
    await setDoc(doc(db, 'company_names', key), { companyId: company.id }).catch(() => undefined);
  }
}
