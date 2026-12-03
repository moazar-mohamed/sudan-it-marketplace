import { Fragment, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import { markChatRead } from '../data/inbox';
import { canEditChatMessage, deleteChatMessage, editChatMessage, IMAGE_ONLY_TEXT, replyExcerpt, sendChatMessage, useOrderChat } from '../data/chat';
import { companyBlockState, setCompanyBlock, useChatBlock } from '../data/chatBlocks';
import { ImageProblem, prepareChatImage } from '../data/chatImage';
import { Icon } from './Icon';
import { useAuth } from '../auth/AuthProvider';
import { CHAT_REPORT_REASONS, ReportLimitReached, reportChatMessage } from '../data/chatReport';
import { auth } from '../firebase';
import type { ChatMessage } from '../data/types';
import { MessageMenu } from './MessageMenu';
import type { MessageAction } from './MessageMenu';
import { JumpToLatest, useChatScroll } from './JumpToLatest';
import { dayLabel, firstUnreadId } from '../data/format';
import { useToast } from './toast';
import { t } from '../i18n';

/** A conversation with the customer: its messages, live, and a box to answer. Opening it marks it read. */
export function ChatPanel({
  chatId,
  senderName,
  title = t('محادثة الطلب'),
  lastReadAt = null,
  customerName = '',
}: {
  chatId: string;
  senderName: string;
  title?: string;
  lastReadAt?: Date | null;
  customerName?: string;
}) {
  const { state: authState } = useAuth();
  // A customer's message being reported, with the chosen reason and note.
  const [reportFor, setReportFor] = useState<ChatMessage | null>(null);
  const [reason, setReason] = useState<string>(CHAT_REPORT_REASONS[0].value);
  const [note, setNote] = useState('');
  const [reportBusy, setReportBusy] = useState(false);
  const sendReport = async () => {
    if (!reportFor || authState.status !== 'authorized') return;
    setReportBusy(true);
    try {
      await reportChatMessage(authState.profile, chatId, customerName, reportFor, reason, note);
      toast(t('تم إرسال البلاغ إلى إدارة المنصة.'));
      setReportFor(null);
      setNote('');
    } catch (e) {
      toast(e instanceof ReportLimitReached ? t('وصلت إلى حد البلاغات اليومي (5). حاول غدًا.') : t('تعذّر إرسال البلاغ.'), 'err');
    } finally {
      setReportBusy(false);
    }
  };
  const { exists, messages, link } = useOrderChat(chatId);
  const { block, workOpen } = useChatBlock(link);
  const blocked = companyBlockState(block, workOpen);
  const toast = useToast();
  // A block by the company does not close an open order's conversation, so it
  // is offered once that is over; undoing one is always offered.
  const toggleBlock = () => {
    if (!link || !block) return;
    const next = !block.byCompany;
    if (next && !window.confirm(t('هل تريد حظر هذا العميل؟') + '\n\n' + t('لن يستطيع أي منكما مراسلة الآخر، إلا في محادثة طلب لم ينتهِ بعد. تبقى الرسائل السابقة ظاهرة، ويمكنكم إلغاء الحظر في أي وقت.'))) return;
    setCompanyBlock(link, block, next).then(
      () => toast(next ? t('تم حظر العميل.') : t('تم إلغاء الحظر.')),
      () => toast(t('تعذّر حفظ التغيير.'), 'err'),
    );
  };
  const [text, setText] = useState('');
  const [busy, setBusy] = useState(false);
  // A reply or an edit the box is on; editing keeps what was being typed.
  const [draft, setDraft] = useState<{ mode: 'reply' | 'edit'; message: ChatMessage } | null>(null);
  const saved = useRef('');
  const input = useRef<HTMLInputElement>(null);
  const picker = useRef<HTMLInputElement>(null);
  // A picture chosen to send (already compressed), with its preview.
  const [picture, setPicture] = useState<{ bytes: Uint8Array; width: number; height: number; src: string } | null>(null);
  const [preparing, setPreparing] = useState(false);
  const [zoom, setZoom] = useState<string | null>(null);
  const choose = async (file: File | undefined) => {
    if (!file) return;
    setPreparing(true);
    try {
      const shrunk = await prepareChatImage(file);
      setPicture({ ...shrunk, src: URL.createObjectURL(new Blob([shrunk.bytes as BlobPart], { type: 'image/jpeg' })) });
    } catch (e) {
      toast(e instanceof ImageProblem ? e.message : t('تعذّر تجهيز الصورة.'), 'err');
    } finally {
      setPreparing(false);
      if (picker.current) picker.current.value = '';
    }
  };
  const dropPicture = () => {
    if (picture) URL.revokeObjectURL(picture.src);
    setPicture(null);
  };
  const box = useRef<HTMLDivElement>(null);
  const items = useMemo(() => messages.map((m) => ({ id: m.id, mine: m.senderRole === 'company' })), [messages]);
  const scroll = useChatScroll(box, items);
  // «رسائل جديدة»: fixed when the chat opens (render it with a key per chat).
  const readAtOpen = useRef(lastReadAt);
  const divider = useRef<string | null | undefined>(undefined);
  if (divider.current === undefined && exists && messages.length > 0) divider.current = firstUnreadId(messages, readAtOpen.current);
  // On opening, the chat starts at the first new message when there is one.
  const jumped = useRef(false);
  useLayoutEffect(() => {
    const el = box.current;
    const marker = el?.querySelector<HTMLElement>('.msg-new');
    if (jumped.current || !el || !marker) return;
    el.scrollTop += marker.getBoundingClientRect().top - el.getBoundingClientRect().top - 12;
    jumped.current = true;
  });
  let day = '';
  // Having it open is reading it: a message that arrives meanwhile is read too.
  useEffect(() => { if (exists) void markChatRead(chatId); }, [chatId, exists, messages.length]);

  const startDraft = (mode: 'reply' | 'edit', message: ChatMessage) => {
    if (mode === 'edit') {
      saved.current = text;
      setText(message.text);
    }
    setDraft({ mode, message });
    input.current?.focus();
  };
  const cancelDraft = () => {
    if (draft?.mode === 'edit') setText(saved.current);
    setDraft(null);
  };

  const act = async (action: MessageAction, m: ChatMessage) => {
    if (action === 'report') setReportFor(m);
    else if (action === 'reply' || action === 'edit') startDraft(action, m);
    else if (action === 'copy') void navigator.clipboard?.writeText(m.text).catch(() => undefined);
    else if (window.confirm(t('حذف هذه الرسالة عند الطرفين؟'))) {
      if (!(await deleteChatMessage(chatId, m))) toast(t('تعذّر حذف الرسالة.'), 'err');
    }
  };

  const send = async () => {
    if ((!text.trim() && !picture) || busy) return;
    setBusy(true);
    if (draft?.mode === 'edit') {
      const ok = text.trim() === draft.message.text || (await editChatMessage(chatId, draft.message, text));
      if (ok) {
        setText(saved.current);
        setDraft(null);
      } else toast(t('انتهت مدة التعديل (15 دقيقة).'), 'err');
    } else {
      const ok = await sendChatMessage(chatId, text, senderName, draft?.mode === 'reply' ? draft.message : null, picture);
      if (ok) {
        setText('');
        setDraft(null);
        dropPicture();
      } else toast(t('تعذّر إرسال الرسالة.'), 'err');
    }
    setBusy(false);
  };
  const byId = new Map(messages.map((m) => [m.id, m]));
  const me = auth.currentUser?.uid;
  return (
    <section className="card" aria-label={t('المحادثة')}>
      <div className="card-h">
        <h3>{title}</h3>
        {block && (block.byCompany || !workOpen) && (
          <button type="button" className="btn sm" onClick={toggleBlock}>{block.byCompany ? t('إلغاء الحظر') : t('حظر العميل')}</button>
        )}
      </div>
      <div className="card-b stack t">
        {exists === false ? <p className="muted">{t('لا توجد محادثة لهذا الطلب (طلب قديم سبق المحادثات).')}</p> : (
          <>
            <div className="msgs" ref={box} onScroll={scroll.onScroll} aria-live="polite">
              {messages.length === 0 && <p className="muted">{t('لا رسائل بعد.')}</p>}
              {messages.map((m) => {
                const thisDay = m.createdAt ? dayLabel(m.createdAt) : day;
                const newDay = thisDay !== day;
                day = thisDay;
                return (
                  <Fragment key={m.id}>
                    {newDay && <div className="msg-day">{thisDay}</div>}
                    {m.id === divider.current && <div className="msg-new" role="separator">{t('رسائل جديدة')}</div>}
                    <MessageMenu
                      mine={m.senderRole === 'company'}
                      onAction={(a) => void act(a, m)}
                      actions={
                        m.deleted
                          ? []
                          : [
                              'reply',
                              'copy',
                              ...(canEditChatMessage(m) ? (['edit'] as const) : []),
                              ...(m.senderId === me
                                ? (['delete'] as const)
                                : m.senderRole === 'customer'
                                  ? (['report'] as const)
                                  : []),
                            ]
                      }
                    >
                      <div id={`msg-${m.id}`} className={`msg ${m.senderRole === 'company' ? 'out' : 'in'}${m.deleted ? ' gone' : ''}`}>
                        {m.replyTo && !m.deleted && (
                          <button
                            type="button"
                            className="msg-quote"
                            onClick={() => document.getElementById(`msg-${m.replyTo!.id}`)?.scrollIntoView({ behavior: 'smooth', block: 'center' })}
                          >
                            <b>{m.replyTo.senderRole === 'company' ? t('أنتم') : t('العميل')}</b>
                            <span>{byId.get(m.replyTo.id)?.deleted ? t('حُذفت هذه الرسالة') : m.replyTo.text}</span>
                          </button>
                        )}
                        {m.image && !m.deleted && (
                          <button type="button" className="msg-img" aria-label={t('عرض الصورة')} onClick={() => setZoom(m.image!.src)}>
                            <img src={m.image.src} alt="" loading="lazy" />
                          </button>
                        )}
                        {m.deleted ? t('حُذفت هذه الرسالة') : m.image && m.text === IMAGE_ONLY_TEXT ? null : m.text}
                        {m.editedAt && !m.deleted && <span className="msg-edited">{t('معدّلة')}</span>}
                      </div>
                    </MessageMenu>
                  </Fragment>
                );
              })}
              <JumpToLatest show={scroll.show} unseen={scroll.unseen} onJump={scroll.jump} />
            </div>
            {draft && (
              <div className="msg-draft">
                <div className="grow" style={{ minWidth: 0 }}>
                  <b>{draft.mode === 'edit' ? t('تعديل الرسالة') : t('الرد على رسالة')}</b>
                  <div className="sub ellipsis">{replyExcerpt(draft.message.text)}</div>
                </div>
                <button type="button" className="btn sm" aria-label={t('إلغاء')} onClick={cancelDraft}>✕</button>
              </div>
            )}
            {picture && (
              <div className="msg-draft">
                <img src={picture.src} alt="" style={{ width: 48, height: 48, objectFit: 'cover', borderRadius: 8 }} />
                <div className="grow sub">{t('اكتب تعليقًا (اختياري) ثم أرسل')}</div>
                <button type="button" className="btn sm" aria-label={t('إزالة الصورة')} onClick={dropPicture}>✕</button>
              </div>
            )}
            {reportFor && (
              <div className="img-view" role="dialog" aria-label={t('الإبلاغ عن رسالة')} onClick={() => setReportFor(null)} style={{ cursor: 'default' }}>
                <div className="card card-b stack" style={{ width: 'min(440px, 100%)', cursor: 'default' }} onClick={(e) => e.stopPropagation()}>
                  <h3>{t('الإبلاغ عن رسالة')}</h3>
                  <div className="msg-draft"><div className="grow sub">{replyExcerpt(reportFor.text)}</div></div>
                  <div className="row" role="radiogroup" aria-label={t('السبب')} style={{ flexWrap: 'wrap' }}>
                    {CHAT_REPORT_REASONS.map((r) => (
                      <button key={r.value} type="button" role="radio" aria-checked={reason === r.value} className={`btn sm${reason === r.value ? ' p' : ''}`} onClick={() => setReason(r.value)}>
                        {r.label}
                      </button>
                    ))}
                  </div>
                  <textarea className="inp" rows={3} maxLength={2000} placeholder={t('ملاحظة (اختياري)')} aria-label={t('ملاحظة')} value={note} onChange={(e) => setNote(e.target.value)} />
                  <div className="row">
                    <button type="button" className="btn" onClick={() => setReportFor(null)}>{t('إلغاء')}</button>
                    <button type="button" className="btn p" disabled={reportBusy} onClick={() => void sendReport()}>{t('إرسال البلاغ')}</button>
                  </div>
                </div>
              </div>
            )}
            {zoom && (
              <div className="img-view" role="dialog" aria-label={t('الصورة')} onClick={() => setZoom(null)}>
                <img src={zoom} alt="" />
              </div>
            )}
            {blocked !== 'none' ? (
              <p className="muted" style={{ textAlign: 'center' }}>{blocked === 'mine' ? t('لقد حظرتم هذا العميل.') : t('لا يمكن الإرسال في هذه المحادثة.')}</p>
            ) : (
            <div className="row">
              {draft?.mode !== 'edit' && (
                <>
                  <input ref={picker} type="file" accept="image/*" hidden onChange={(e) => void choose(e.target.files?.[0])} />
                  <button type="button" className="btn" aria-label={t('إرسال صورة')} disabled={preparing || busy} onClick={() => picker.current?.click()}>
                    <Icon name="image" />
                  </button>
                </>
              )}
              <input ref={input} className="inp" value={text} placeholder={t('اكتب رسالة للعميل…')} aria-label={t('رسالة')} maxLength={2000} onChange={(e) => setText(e.target.value)} onKeyDown={(e) => (e.key === 'Escape' && draft ? cancelDraft() : e.key === 'Enter' && void send())} />
              <button type="button" className="btn p" disabled={busy || preparing || (!text.trim() && !picture)} onClick={() => void send()}>{draft?.mode === 'edit' ? t('حفظ') : t('إرسال')}</button>
            </div>
            )}
          </>
        )}
      </div>
    </section>
  );
}
