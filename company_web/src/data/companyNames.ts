import { doc, getDoc, type Firestore, type WriteBatch } from 'firebase/firestore';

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
