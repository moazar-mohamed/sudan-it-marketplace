import { useEffect, useState } from 'react';
import { doc, onSnapshot, serverTimestamp, setDoc } from 'firebase/firestore';
import { db } from '../firebase';

/*
 * Blocking in conversations: chat_blocks/{customerId}_{companyId}, and
 * {customerId}_{technicianId} for a technician. The rules refuse messages while
 * one stands, in every conversation of the two; a company's block does not close
 * the conversation of an order or service request that is still open.
 */

export interface ChatBlock {
  byCustomer: boolean;
  byCompany: boolean;
}

/** Who the customer blocks: a company, or a technician. */
export type BlockTarget = { companyId: string } | { technicianId: string };

const idOf = (target: BlockTarget): string => ('companyId' in target ? target.companyId : target.technicianId);

/** null while it loads; neither side blocked when it was never written. */
export function useChatBlock(customerId: string, otherId: string): ChatBlock | null {
  const key = customerId && otherId ? `${customerId}_${otherId}` : '';
  const [state, setState] = useState<{ key: string; block: ChatBlock | null }>({ key, block: null });
  useEffect(() => {
    if (!key) return;
    const none = { byCustomer: false, byCompany: false };
    return onSnapshot(
      doc(db, 'chat_blocks', key),
      (snap) => {
        const d = snap.data();
        setState({ key, block: d ? { byCustomer: d.byCustomer === true, byCompany: d.byCompany === true } : none });
      },
      () => setState({ key, block: none }),
    );
  }, [key]);
  return state.key === key ? state.block : null;
}

export const setCustomerBlock = (customerId: string, target: BlockTarget, current: ChatBlock, blocked: boolean): Promise<void> =>
  setDoc(doc(db, 'chat_blocks', `${customerId}_${idOf(target)}`), {
    customerId,
    companyId: 'companyId' in target ? target.companyId : '',
    technicianId: 'technicianId' in target ? target.technicianId : '',
    byCustomer: blocked,
    byCompany: current.byCompany,
    updatedAt: serverTimestamp(),
  });

/** Why the customer cannot write: they blocked the other side, the other side closed it, or nothing. */
export function customerBlockState(block: ChatBlock | null, workOpen: boolean): 'none' | 'mine' | 'theirs' {
  if (!block) return 'none';
  if (block.byCustomer) return 'mine';
  return block.byCompany && !workOpen ? 'theirs' : 'none';
}
