import { FirebaseError } from 'firebase/app';
import {
  deleteUser,
  EmailAuthProvider,
  GoogleAuthProvider,
  reauthenticateWithCredential,
  reauthenticateWithPopup,
} from 'firebase/auth';
import type { User } from 'firebase/auth';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocFromServer,
  getDocsFromServer,
  query,
  serverTimestamp,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';
import { db, signOutHere } from '../firebase';
import { t } from '../i18n';
import { hasPassword } from './account';

/*
 * A customer deletes their own account. Their login, profile, favourites,
 * notifications and join request go at once, and their name comes off their
 * reviews. What old orders, conversations and reports hold of them is wiped 90
 * days later (platform_admin_web/src/data/wipeDeleted.ts; the app does the same
 * in account_deletion.dart).
 */

/** An order or a request in one of these is still going. */
export const OPEN_ORDER = ['processing', 'out_for_delivery'];
export const OPEN_REQUEST = ['pending', 'accepted', 'in_progress'];

let deleting = false;
/** True while the account is being deleted: a missing profile is then expected. */
export const isDeletingAccount = (): boolean => deleting;

const codeOf = (e: unknown): string => (e instanceof FirebaseError ? e.code.replace(/^auth\//, '') : 'unknown');

const failure = (e: unknown): string => {
  switch (codeOf(e)) {
    case 'wrong-password':
    case 'invalid-credential': return t('كلمة المرور غير صحيحة.');
    case 'user-mismatch': return t('اختر حساب Google نفسه الذي دخلت به.');
    case 'too-many-requests': return t('محاولات كثيرة. يرجى الانتظار ثم المحاولة مرة أخرى.');
    case 'popup-blocked': return t('منع المتصفح نافذة تسجيل الدخول باستخدام Google. اسمح بالنوافذ المنبثقة لهذا الموقع ثم حاول مرة أخرى.');
    default: return t('تعذّر حذف الحساب. تحقق من اتصالك وحاول مرة أخرى.');
  }
};

/**
 * Null when the account is gone (the page then leaves for the visitor's site),
 * '' when the person closed the Google window, otherwise what to show.
 */
export async function deleteMyAccount(user: User, password: string): Promise<string | null> {
  try {
    if (hasPassword(user)) {
      await reauthenticateWithCredential(user, EmailAuthProvider.credential(user.email ?? '', password));
    } else {
      await reauthenticateWithPopup(user, new GoogleAuthProvider());
    }
  } catch (e) {
    const code = codeOf(e);
    return code === 'popup-closed-by-user' || code === 'cancelled-popup-request' ? '' : failure(e);
  }

  const uid = user.uid;
  try {
    const mine = (name: string) => getDocsFromServer(query(collection(db, name), where('customerId', '==', uid)));
    const [orders, requests] = await Promise.all([mine('orders'), mine('service_requests')]);
    if (
      orders.docs.some((d) => OPEN_ORDER.includes(String(d.data().orderStatus))) ||
      requests.docs.some((d) => OPEN_REQUEST.includes(String(d.data().status)))
    ) {
      return t('لديك طلب لم يكتمل بعد. أكمله أو ألغه أولًا، ثم احذف حسابك.');
    }

    // The name comes off the reviews while the account can still do it.
    for (const source of [...orders.docs, ...requests.docs]) {
      const data = source.data();
      if (data.orderStatus !== 'completed' && data.status !== 'completed') continue;
      const review = await getDocFromServer(doc(db, 'reviews', source.id));
      if (review.exists() && review.data().authorName) await updateDoc(review.ref, { authorName: '' });
    }

    const [favorites, notices] = await Promise.all([
      getDocsFromServer(collection(db, 'users', uid, 'favorites')),
      getDocsFromServer(query(collection(db, 'notifications'), where('recipientType', '==', 'customer'), where('recipientId', '==', uid))),
    ]);
    for (const d of [...favorites.docs, ...notices.docs]) await deleteDoc(d.ref);

    const application = doc(db, 'company_applications', uid);
    const applied = (await getDoc(application)).exists();

    deleting = true;
    const batch = writeBatch(db);
    batch.set(doc(db, 'deleted_accounts', uid), { id: uid, deletedAt: serverTimestamp(), deletedBy: uid });
    batch.delete(doc(db, 'users', uid));
    if (applied) batch.delete(application);
    await batch.commit();
  } catch (e) {
    deleting = false;
    return failure(e);
  }

  // The account is gone from here on. Should the login itself stay behind, the
  // record above keeps it out; it just cannot be used again.
  await deleteUser(user).catch(() => undefined);
  await signOutHere('/delete-account?done=1');
  return null;
}
