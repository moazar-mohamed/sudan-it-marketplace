import { useEffect, useState } from 'react';
import { doc, onSnapshot, serverTimestamp, setDoc, type DocumentData } from 'firebase/firestore';
import { db } from '../firebase';

/*
 * Blocking in conversations: chat_blocks/{customerId}_{companyId}. The rules
 * refuse messages while one stands, in every conversation of the two; the
 * company's block does not close the conversation of an order or service
 * request that is still open.
 */

export interface ChatBlock {
  byCustomer: boolean;
  byCompany: boolean;
}

const NONE: ChatBlock = { byCustomer: false, byCompany: false };

/** What the conversation document says it is about (null until it loads). */
export interface ChatLink {
  customerId: string;
  companyId: string;
  orderId: string;
  serviceRequestId: string;
}

const text = (v: unknown): string => (typeof v === 'string' ? v : '');

export const chatLink = (d: DocumentData | undefined): ChatLink | null =>
  d ? { customerId: text(d.customerId), companyId: text(d.companyId), orderId: text(d.orderId), serviceRequestId: text(d.serviceRequestId) } : null;

/** The block between the two (null while it loads) and whether this conversation's order or request is still open. */
export function useChatBlock(link: ChatLink | null): { block: ChatBlock | null; workOpen: boolean } {
  const key = link && link.customerId && link.companyId ? `${link.customerId}_${link.companyId}` : '';
  const workPath = link?.orderId ? `orders/${link.orderId}` : link?.serviceRequestId ? `service_requests/${link.serviceRequestId}` : '';
  const [block, setBlock] = useState<{ key: string; value: ChatBlock }>({ key: '', value: NONE });
  const [work, setWork] = useState<{ path: string; open: boolean }>({ path: '', open: false });

  useEffect(() => {
    if (!key) return;
    return onSnapshot(
      doc(db, 'chat_blocks', key),
      (s) => setBlock({ key, value: { byCustomer: s.data()?.byCustomer === true, byCompany: s.data()?.byCompany === true } }),
      () => setBlock({ key, value: NONE }),
    );
  }, [key]);

  useEffect(() => {
    if (!workPath) return;
    return onSnapshot(
      doc(db, workPath),
      (s) => {
        const d = s.data();
        const status = text(d?.orderStatus) || text(d?.status);
        setWork({ path: workPath, open: d !== undefined && !['rejected', 'completed', 'cancelled'].includes(status) });
      },
      () => setWork({ path: workPath, open: false }),
    );
  }, [workPath]);

  return { block: key !== '' && block.key === key ? block.value : null, workOpen: workPath !== '' && work.path === workPath && work.open };
}

export const setCompanyBlock = (link: ChatLink, current: ChatBlock, blocked: boolean): Promise<void> =>
  setDoc(doc(db, 'chat_blocks', `${link.customerId}_${link.companyId}`), {
    customerId: link.customerId,
    companyId: link.companyId,
    technicianId: '',
    byCustomer: current.byCustomer,
    byCompany: blocked,
    updatedAt: serverTimestamp(),
  });

/** Why the company cannot write: it blocked the customer, the customer closed it, or nothing. */
export function companyBlockState(block: ChatBlock | null, workOpen: boolean): 'none' | 'mine' | 'theirs' {
  if (!block) return 'none';
  if (block.byCompany && !workOpen) return 'mine';
  return block.byCustomer ? 'theirs' : 'none';
}
