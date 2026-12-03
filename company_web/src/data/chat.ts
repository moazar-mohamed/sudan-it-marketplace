import { Bytes, collection, deleteField, doc, getDoc, onSnapshot, orderBy, query, serverTimestamp, writeBatch } from 'firebase/firestore';
import { useEffect, useState } from 'react';
import { auth, db } from '../firebase';
import { mapMessage } from './mappers';
import { chatLink, type ChatLink } from './chatBlocks';
import { pushChatMessage } from './pushRelay';
import type { ChatMessage } from './types';

/** The order's conversation: null while loading, false when the order has none. */
export function useOrderChat(orderId: string): { exists: boolean | null; messages: ChatMessage[]; link: ChatLink | null } {
  const [exists, setExists] = useState<boolean | null>(null);
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [link, setLink] = useState<ChatLink | null>(null);
  useEffect(() => {
    setExists(null);
    setLink(null);
    const offChat = onSnapshot(doc(db, 'chats', orderId), (s) => {
      setExists(s.exists());
      setLink(chatLink(s.data()));
    }, () => setExists(false));
    const offMessages = onSnapshot(
      query(collection(db, 'chats', orderId, 'messages'), orderBy('createdAt', 'asc')),
      (s) => setMessages(s.docs.map((d) => mapMessage(d.id, d.data()))),
      () => setMessages([]),
    );
    return () => {
      offChat();
      offMessages();
    };
  }, [orderId]);
  return { exists, messages, link };
}

/**
 * Sends a text message as the company, in one batch with the conversation's
 * last-message update (the rules require both together). Returns false when the
 * order has no conversation or the write is refused.
 */
/** The text of a picture sent without a caption (what previews and pushes show). */
export const IMAGE_ONLY_TEXT = '📷 صورة';

/** How long after sending a message its sender may still edit it (as firestore.rules). */
export const EDIT_WINDOW_MS = 15 * 60_000;

/** The start of a message as a reply quotes it (the rules allow 200 characters). */
export const replyExcerpt = (text: string): string => (text.length > 140 ? `${text.slice(0, 140)}…` : text);

/** Whether this admin wrote [message] and may still edit it. */
export const canEditChatMessage = (message: ChatMessage, now = Date.now()): boolean =>
  message.senderId === auth.currentUser?.uid &&
  !message.deleted &&
  message.createdAt !== null &&
  now - message.createdAt.getTime() < EDIT_WINDOW_MS;

export async function sendChatMessage(
  chatId: string,
  text: string,
  senderName: string,
  replyTo: ChatMessage | null = null,
  image: { bytes: Uint8Array; width: number; height: number } | null = null,
): Promise<boolean> {
  const user = auth.currentUser;
  const clean = text.trim() || (image ? IMAGE_ONLY_TEXT : '');
  if (!user || !clean || clean.length > 2000) return false;
  try {
    if (!(await getDoc(doc(db, 'chats', chatId))).exists()) return false;
    const chatRef = doc(db, 'chats', chatId);
    const messageRef = doc(collection(db, 'chats', chatId, 'messages'));
    const batch = writeBatch(db);
    batch.set(messageRef, {
      id: messageRef.id,
      senderId: user.uid,
      senderRole: 'company',
      senderName: senderName.slice(0, 200),
      text: clean,
      createdAt: serverTimestamp(),
      ...(replyTo ? { replyTo: { id: replyTo.id, text: replyExcerpt(replyTo.text), senderRole: replyTo.senderRole } } : {}),
      ...(image ? { image: Bytes.fromUint8Array(image.bytes), imageWidth: image.width, imageHeight: image.height } : {}),
    });
    batch.update(chatRef, {
      lastMessageId: messageRef.id,
      lastMessageText: clean,
      lastMessageAt: serverTimestamp(),
      lastMessageSenderRole: 'company',
      updatedAt: serverTimestamp(),
      companyLastReadAt: serverTimestamp(),
    });
    await batch.commit();
    // The customer gets it on their phones and browsers (best effort).
    void pushChatMessage(chatId, messageRef.id);
    return true;
  } catch {
    return false;
  }
}

/**
 * Edits (text) or deletes (null) one of this admin's own messages, keeping the
 * text it replaces in its history for Platform Admin, and the chat's preview
 * when it is the last message. Returns false when it is refused.
 */
async function reviseChatMessage(chatId: string, message: ChatMessage, text: string | null): Promise<boolean> {
  try {
    const chatRef = doc(db, 'chats', chatId);
    const chat = await getDoc(chatRef);
    const messageRef = doc(chatRef, 'messages', message.id);
    const count = message.editCount + 1;
    const batch = writeBatch(db);
    batch.update(
      messageRef,
      text === null
        ? {
            deleted: true,
            deletedAt: serverTimestamp(),
            text: '',
            editCount: count,
            ...(message.image ? { image: deleteField(), imageWidth: deleteField(), imageHeight: deleteField() } : {}),
          }
        : { text, editedAt: serverTimestamp(), editCount: count },
    );
    batch.set(doc(messageRef, 'history', String(count)), {
      text: message.text,
      kind: text === null ? 'delete' : 'edit',
      at: serverTimestamp(),
      by: message.senderId,
    });
    if (chat.data()?.lastMessageId === message.id) batch.update(chatRef, { lastMessageText: text ?? '' });
    await batch.commit();
    return true;
  } catch {
    return false;
  }
}

export const editChatMessage = (chatId: string, message: ChatMessage, text: string): Promise<boolean> =>
  reviseChatMessage(chatId, message, text.trim());

export const deleteChatMessage = (chatId: string, message: ChatMessage): Promise<boolean> =>
  reviseChatMessage(chatId, message, null);
