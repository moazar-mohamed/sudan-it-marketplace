import { collection, doc, getDoc, serverTimestamp, setDoc, Timestamp, writeBatch } from 'firebase/firestore';
import type { Profile } from '../auth/AuthProvider';
import { db } from '../firebase';
import { t } from '../i18n';
import { pushToPhone } from './pushRelay';
import type { ChatMessage } from './types';

// A company admin reports a customer's chat message to the platform team,
// through the same reports collection (and the same 5-a-day limit) as the site
// and the app. The report carries the message's text as it is now.

/** Why a chat message is reported. */
export const CHAT_REPORT_REASONS = [
  { value: 'chat_abuse', label: t('إساءة') },
  { value: 'chat_fraud', label: t('احتيال') },
  { value: 'chat_spam', label: t('إزعاج') },
  { value: 'chat_other', label: t('أخرى') },
] as const;

const REPORTS_PER_DAY = 5;
const WINDOW_MS = 24 * 60 * 60 * 1000;

export class ReportLimitReached extends Error {}

export async function reportChatMessage(
  profile: Profile,
  chatId: string,
  customerName: string,
  message: ChatMessage,
  reason: string,
  note: string,
): Promise<void> {
  const reportRef = doc(collection(db, 'reports'));
  const quotaRef = doc(db, 'report_quota', profile.uid);
  const quota = await getDoc(quotaRef);
  const stored = quota.data();
  const current = typeof stored?.next === 'number' ? stored.next : 0;
  const stamp = stored?.[`t${current}`];
  if (stamp instanceof Timestamp && Date.now() - stamp.toDate().getTime() < WINDOW_MS) throw new ReportLimitReached();
  const subject = t('بلاغ عن رسالة في محادثة مع {0}', customerName || t('عميل')).slice(0, 120);

  const batch = writeBatch(db);
  batch.set(reportRef, {
    id: reportRef.id,
    reporterId: profile.uid,
    reporterRole: 'company_admin',
    reporterName: profile.fullName.slice(0, 120),
    reporterEmail: profile.email.slice(0, 200),
    companyId: profile.companyId,
    reason,
    subject,
    details: note.trim() || t('بلاغ عن رسالة'),
    chatRef: { chatId, messageId: message.id, text: message.text, senderRole: message.senderRole },
    status: 'new',
    resolution: '',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
  });
  if (quota.exists()) {
    batch.update(quotaRef, { [`t${current}`]: serverTimestamp(), next: (current + 1) % REPORTS_PER_DAY, lastReportId: reportRef.id });
  } else {
    batch.set(quotaRef, { t0: serverTimestamp(), next: 1, lastReportId: reportRef.id });
  }
  await batch.commit();

  // The Platform Admins are told, in their panel and as a push (best effort).
  const noticeId = `${reportRef.id}_new_report`;
  try {
    await setDoc(doc(db, 'notifications', noticeId), {
      id: noticeId,
      recipientType: 'platform_admin',
      recipientId: 'platform',
      reportId: reportRef.id,
      type: 'new_report',
      productName: subject,
      isRead: false,
      createdAt: serverTimestamp(),
      senderId: profile.uid,
    });
    void pushToPhone(noticeId);
  } catch {
    /* the report itself is sent */
  }
}
