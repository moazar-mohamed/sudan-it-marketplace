import {
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  Timestamp,
  updateDoc,
  where,
  type Firestore,
} from 'firebase/firestore';

/*
 * What a deleted customer left in other people's records is wiped 90 days after
 * the deletion (the privacy policy says so): the name, phone and address on
 * orders and service requests, the receipts, the conversations and the reports.
 * What was sold, for how much and when stays: it is the company's record.
 * There is no server on this plan, so it runs when the panel is opened. The
 * rules refuse every one of these writes before the 90 days.
 */

export const WIPE_AFTER_DAYS = 90;
/** Past the limit by a little, so a fast clock here never asks too early. */
const MARGIN_MS = 60 * 60 * 1000;

const ORDER_OVER = new Set(['completed', 'cancelled']);
const REQUEST_OVER = new Set(['rejected', 'completed', 'cancelled']);

/** The accounts whose 90 days have passed and that are not wiped yet. */
export async function accountsToWipe(db: Firestore, now = Date.now()): Promise<string[]> {
  const before = Timestamp.fromMillis(now - WIPE_AFTER_DAYS * 86_400_000 - MARGIN_MS);
  const due = await getDocs(query(collection(db, 'deleted_accounts'), where('deletedAt', '<=', before)));
  return due.docs.filter((d) => d.data().wipedAt === undefined).map((d) => d.id);
}

/** Deletes a conversation and everything in it; the conversation last, as the rules read it. */
async function deleteConversation(db: Firestore, name: 'chats' | 'customerTechChats', id: string): Promise<void> {
  const messages = await getDocs(collection(db, name, id, 'messages'));
  for (const message of messages.docs) {
    if (name === 'chats') {
      const history = await getDocs(collection(message.ref, 'history'));
      for (const revision of history.docs) await deleteDoc(revision.ref);
    }
    await deleteDoc(message.ref);
  }
  await deleteDoc(doc(db, name, id));
}

/** Wipes one account. Safe to run again: it finishes what an earlier run left. */
export async function wipeAccount(db: Firestore, uid: string): Promise<boolean> {
  let finished = true;

  const orders = await getDocs(query(collection(db, 'orders'), where('customerId', '==', uid)));
  for (const order of orders.docs) {
    const data = order.data();
    if (!ORDER_OVER.has(String(data.orderStatus))) {
      finished = false; // still going: the company needs to reach the customer
      continue;
    }
    if (data.customerName || data.contactPhone || data.deliveryAddress || data.deliveryLatitude !== undefined || data.receiptFileName !== undefined) {
      await updateDoc(order.ref, {
        customerName: '',
        contactPhone: '',
        deliveryAddress: '',
        deliveryLatitude: deleteField(),
        deliveryLongitude: deleteField(),
        receiptFileName: deleteField(),
      });
    }
    const receipt = doc(db, 'order_receipts', order.id);
    if ((await getDoc(receipt)).exists()) await deleteDoc(receipt);
  }

  const requests = await getDocs(query(collection(db, 'service_requests'), where('customerId', '==', uid)));
  for (const request of requests.docs) {
    const data = request.data();
    if (!REQUEST_OVER.has(String(data.status))) {
      finished = false;
      continue;
    }
    if (data.customerName || data.contactPhone || data.address || data.details || data.latitude !== undefined) {
      await updateDoc(request.ref, {
        customerName: '',
        contactPhone: '',
        address: '',
        details: '',
        latitude: deleteField(),
        longitude: deleteField(),
      });
    }
    const receipt = doc(db, 'service_receipts', request.id);
    if ((await getDoc(receipt)).exists()) await deleteDoc(receipt);
  }

  if (finished) {
    for (const name of ['chats', 'customerTechChats'] as const) {
      const chats = await getDocs(query(collection(db, name), where('customerId', '==', uid)));
      for (const chat of chats.docs) await deleteConversation(db, name, chat.id);
    }
    const reports = await getDocs(query(collection(db, 'reports'), where('reporterId', '==', uid)));
    for (const report of reports.docs) await deleteDoc(report.ref);
    const notices = await getDocs(
      query(collection(db, 'notifications'), where('recipientType', '==', 'customer'), where('recipientId', '==', uid)),
    );
    for (const notice of notices.docs) await deleteDoc(notice.ref);
    for (const [name, field] of [['usage_days', 'userId'], ['product_views', 'userId'], ['chat_blocks', 'customerId']] as const) {
      const marks = await getDocs(query(collection(db, name), where(field, '==', uid)));
      for (const mark of marks.docs) await deleteDoc(mark.ref);
    }
    const application = doc(db, 'company_applications', uid);
    if ((await getDoc(application)).exists()) await deleteDoc(application);
    await updateDoc(doc(db, 'deleted_accounts', uid), { wipedAt: serverTimestamp() });
  }
  return finished;
}

/** Wipes every account that is due; one that fails does not stop the others. */
export async function wipeDueAccounts(db: Firestore): Promise<void> {
  for (const uid of await accountsToWipe(db)) await wipeAccount(db, uid).catch(() => undefined);
}
