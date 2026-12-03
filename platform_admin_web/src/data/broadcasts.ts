import { useEffect, useState } from 'react';
import { collection, doc, limit, onSnapshot, orderBy, query, serverTimestamp, writeBatch } from 'firebase/firestore';
import { auth, db } from '../firebase';
import type { TranslationKey } from '../i18n/dictionary';
import { stageAudit } from './auditLog';
import { pushBroadcast } from './pushRelay';

/*
 * A push Platform Admin sends to every customer, every company, or both
 * (platform_broadcasts). The panel writes it (the rules check the texts, the
 * link and the sender) and asks the push relay to send it to the topics the
 * apps and browsers follow; the relay then writes back when it went out and to
 * how many topics. A broadcast is never changed or removed: the list is the
 * history of what was sent.
 */

export const BROADCAST_AUDIENCES = ['all', 'customers', 'companies'] as const;
export type BroadcastAudience = (typeof BROADCAST_AUDIENCES)[number];

/** As in firestore.rules: short, like a phone notification. */
export const MAX_BROADCAST_TITLE = 65;
export const MAX_BROADCAST_BODY = 240;

/** A link must be a page of the platform's own sites (firestore.rules and the relay say the same). */
const LINK = /^https:\/\/((company|tech)\.)?sictm\.net(\/[^ ]*)?$/;

export interface BroadcastDraft {
  audience: BroadcastAudience;
  titleAr: string;
  bodyAr: string;
  titleEn: string;
  bodyEn: string;
  linkUrl: string;
}

export const EMPTY_BROADCAST: BroadcastDraft = {
  audience: 'all',
  titleAr: '',
  bodyAr: '',
  titleEn: '',
  bodyEn: '',
  linkUrl: '',
};

export interface Broadcast extends BroadcastDraft {
  id: string;
  senderName: string;
  createdAt: Date | null;
  /** Written by the relay once it sent it; null while it has not (or could not). */
  sentAt: Date | null;
}

/** What stops [draft] from being sent, or null when it can go. */
export function broadcastProblem(draft: BroadcastDraft): TranslationKey | null {
  const titleAr = draft.titleAr.trim();
  const bodyAr = draft.bodyAr.trim();
  const titleEn = draft.titleEn.trim();
  const bodyEn = draft.bodyEn.trim();
  if (!titleAr || !bodyAr) return 'broadcast.error.arabic';
  if (Boolean(titleEn) !== Boolean(bodyEn)) return 'broadcast.error.english';
  if (titleAr.length > MAX_BROADCAST_TITLE || titleEn.length > MAX_BROADCAST_TITLE) return 'broadcast.error.titleLong';
  if (bodyAr.length > MAX_BROADCAST_BODY || bodyEn.length > MAX_BROADCAST_BODY) return 'broadcast.error.bodyLong';
  const link = draft.linkUrl.trim();
  if (link && (link.length > 300 || !LINK.test(link))) return 'broadcast.error.link';
  return null;
}

/**
 * Saves the broadcast with its activity entry, then asks the relay to send it.
 * `pushed` is false when the relay did not send it (offline, or an older relay
 * that does not know broadcasts yet): it is saved either way.
 */
export async function sendBroadcast(draft: BroadcastDraft, senderName: string): Promise<{ pushed: boolean }> {
  const user = auth.currentUser;
  if (!user) throw new Error('Not signed in.');
  const ref = doc(collection(db, 'platform_broadcasts'));
  const batch = writeBatch(db);
  batch.set(ref, {
    audience: draft.audience,
    titleAr: draft.titleAr.trim(),
    bodyAr: draft.bodyAr.trim(),
    titleEn: draft.titleEn.trim(),
    bodyEn: draft.bodyEn.trim(),
    linkUrl: draft.linkUrl.trim(),
    senderId: user.uid,
    senderName: senderName.trim().slice(0, 200),
    createdAt: serverTimestamp(),
  });
  stageAudit(batch, {
    action: 'broadcast.send',
    targetType: 'settings',
    targetId: ref.id,
    targetName: draft.titleAr.trim(),
    detail: draft.audience,
  });
  await batch.commit();
  return { pushed: await pushBroadcast(ref.id) };
}

const toDate = (value: unknown): Date | null =>
  value && typeof (value as { toDate?: unknown }).toDate === 'function' ? (value as { toDate: () => Date }).toDate() : null;
const text = (value: unknown): string => (typeof value === 'string' ? value : '');

/** The latest broadcasts, newest first. */
export function useBroadcasts(max = 30): { status: 'loading' | 'ready' | 'error'; items: Broadcast[] } {
  const [state, setState] = useState<{ status: 'loading' | 'ready' | 'error'; items: Broadcast[] }>({ status: 'loading', items: [] });
  useEffect(
    () =>
      onSnapshot(
        query(collection(db, 'platform_broadcasts'), orderBy('createdAt', 'desc'), limit(max)),
        (snapshot) =>
          setState({
            status: 'ready',
            items: snapshot.docs.map((d) => {
              const data = d.data();
              return {
                id: d.id,
                audience: BROADCAST_AUDIENCES.find((a) => a === data.audience) ?? 'all',
                titleAr: text(data.titleAr),
                bodyAr: text(data.bodyAr),
                titleEn: text(data.titleEn),
                bodyEn: text(data.bodyEn),
                linkUrl: text(data.linkUrl),
                senderName: text(data.senderName),
                createdAt: toDate(data.createdAt),
                sentAt: toDate(data.sentAt),
              };
            }),
          }),
        () => setState({ status: 'error', items: [] }),
      ),
    [max],
  );
  return state;
}
