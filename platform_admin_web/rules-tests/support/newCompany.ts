import { doc, writeBatch, type Firestore, type WriteBatch } from 'firebase/firestore';
import { companyNameKey } from '../../src/data/companyNames';

/** The name's claim, which every new company needs in the same write. */
export function claimName(batch: WriteBatch, db: unknown, id: string, name: unknown) {
  if (typeof name !== 'string' || name === '') return;
  batch.set(doc(db as Firestore, 'company_names', companyNameKey(name)), { companyId: id });
}

/** A new company as the dashboard writes it: the document and its name's claim. */
export function setNewCompany(db: unknown, id: string, data: Record<string, unknown>) {
  const batch = writeBatch(db as Firestore);
  batch.set(doc(db as Firestore, 'companies', id), data);
  claimName(batch, db, id, data.name);
  return batch.commit();
}
