import { useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import type { KeyboardEvent } from 'react';
import { Link, useLocation, useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { EmptyState, ErrorState, Skeleton } from '../components/Bits';
import { Icon, PATHS } from '../components/Icon';
import { JumpToLatest, useJumpToLatest } from '../components/JumpToLatest';
import { ChatItemCard } from '../components/ChatItemCard';
import { MessageMenu } from '../components/MessageMenu';
import { prepareChatImage, ReceiptProblem } from '../data/receiptImage';
import { ReportMessage } from '../components/ReportMessage';
import { BlockedBar, BlockMenu } from '../components/BlockControls';
import { customerBlockState, useChatBlock } from '../data/chatBlocks';
import type { MessageAction } from '../components/MessageMenu';
import {
  activityAt,
  IMAGE_ONLY_TEXT,
  canEditMessage,
  deleteMessage,
  editMessage,
  replyExcerpt,
  dayLabel,
  firstUnreadId,
  ChatRefused,
  isCompanyChat,
  chatSubject,
  isInquiry,
  isUnread,
  markRead,
  MESSAGE_MAX,
  openProductInquiry,
  openServiceInquiry,
  openCompanyChat,
  readByCompany,
  sendMessage,
  useConversation,
  useConversations,
  useMessages,
} from '../data/chats';
import { useAccount, useCatalog } from '../data/DataProvider';
import { usePageTitle } from '../data/pageTitle';
import { formatDate, formatDateTime } from '../data/format';
import { useOrder } from '../data/hooks';
import { ORDER_STATUS } from '../data/orders';
import { REQUEST_STATUS, useServiceRequest } from '../data/serviceRequests';
import type { ChatMessage, Conversation } from '../data/types';
import { t } from '../i18n';
import { BusyLabel } from '../components/BusyLabel';

const timeOf = (d: Date): string => formatDateTime(d).split(' ').slice(1).join(' ');

function ChatList({ items, activeId }: { items: Conversation[]; activeId: string }) {
  const [search, setSearch] = useState('');
  const [unreadOnly, setUnreadOnly] = useState(false);
  const term = search.trim().toLowerCase();
  const shown = items.filter(
    (c) =>
      (!unreadOnly || isUnread(c)) &&
      (term === '' || `${c.companyName} ${chatSubject(c)} ${c.lastMessageText}`.toLowerCase().includes(term)),
  );
  return (
    <section className="tile chat-list" aria-label={t('قائمة المحادثات')}>
      <h1>{t('المحادثات')}</h1>
      <input className="chat-search" type="search" placeholder={t('ابحث في المحادثات')} aria-label={t('ابحث في المحادثات')} value={search} onChange={(e) => setSearch(e.target.value)} />
      <div className="chips">
        <button className={`chip-link small${unreadOnly ? '' : ' on'}`} onClick={() => setUnreadOnly(false)}>{t('الكل')}</button>
        <button className={`chip-link small${unreadOnly ? ' on' : ''}`} onClick={() => setUnreadOnly(true)}>{t('غير المقروءة')}</button>
      </div>
      <div className="chat-rows">
        {shown.length === 0 && <div className="empty">{t('لا توجد محادثات هنا.')}</div>}
        {shown.map((c) => {
          const unread = isUnread(c);
          return (
            <Link key={c.id} to={`/chats/${c.id}`} className={`chat-row${c.id === activeId ? ' on' : ''}${unread ? ' unread' : ''}`}>
              <span className="avatar">{[...c.companyName][0] ?? t('؟')}</span>
              <span className="grow chat-row-text">
                <strong>{c.companyName}</strong>
                {chatSubject(c) !== '' && <span className="pmeta">{chatSubject(c)}</span>}
                <span className="chat-last">
                  {c.lastMessageText
                    ? `${c.lastMessageSenderRole === 'customer' ? t('أنت: ') : ''}${c.lastMessageText}`
                    : c.lastMessageAt
                      ? t('حُذفت هذه الرسالة')
                      : t('لا توجد رسائل بعد')}
                </span>
              </span>
              <span className="chat-row-side">
                <span className="pmeta">{formatDate(activityAt(c))}</span>
                {unread && <span className="chat-dot" role="img" aria-label={t('غير مقروءة')} />}
              </span>
            </Link>
          );
        })}
      </div>
    </section>
  );
}

/** What the conversation is about, with its live status, one click from its page. */
function ChatContext({ conversation, compact }: { conversation: Conversation; compact: boolean }) {
  const { order } = useOrder(conversation.orderId ?? '');
  const { request } = useServiceRequest(conversation.serviceRequestId);
  const subject = chatSubject(conversation);

  // A general conversation with the company is about nothing in particular.
  if (isCompanyChat(conversation)) return null;
  if (conversation.orderId) {
    const status = order ? ORDER_STATUS[order.orderStatus] : null;
    return (
      <Link to={`/orders/${conversation.orderId}`} className="chat-context">
        <Icon d={PATHS.box} size={18} />
        <span className="grow">{t('طلب:')}{' '}{subject}</span>
        {status && <span className={`status ${status.tone}`}>{status.label}</span>}
      </Link>
    );
  }
  if (conversation.serviceRequestId) {
    const status = request ? REQUEST_STATUS[request.status] : null;
    return (
      <Link to={`/requests/${conversation.serviceRequestId}`} className="chat-context">
        <Icon d={PATHS.box} size={18} />
        <span className="grow">{t('طلب خدمة:')}{' '}{subject}</span>
        {status && <span className={`status ${status.tone}`}>{status.label}</span>}
      </Link>
    );
  }
  // A question before ordering: the product or service itself, as it stands now.
  return (
    <ChatItemCard
      productId={conversation.productId}
      companyServiceId={conversation.companyServiceId}
      name={subject}
      compact={compact}
    />
  );
}

/** What the reader is doing with a message from the composer: answering it or editing it. */
type Draft = { mode: 'reply' | 'edit'; message: ChatMessage } | null;

function Bubble({
  message,
  conversation,
  mine,
  quoted,
  onDraft,
}: {
  message: ChatMessage;
  conversation: Conversation;
  mine: boolean;
  /** The message a reply quotes, when it is loaded (to show it deleted). */
  quoted: ChatMessage | undefined;
  onDraft: (draft: Draft) => void;
}) {
  const read = mine && readByCompany(conversation, message);
  const [error, setError] = useState('');
  const [zoom, setZoom] = useState(false);
  const [reporting, setReporting] = useState(false);
  const actions: MessageAction[] = message.deleted || message.pending
    ? []
    : [
        'reply',
        'copy',
        ...(canEditMessage(message, mine) ? (['edit'] as const) : []),
        ...(mine ? (['delete'] as const) : (['report'] as const)),
      ];

  function act(action: MessageAction) {
    setError('');
    if (action === 'report') setReporting(true);
    else if (action === 'reply' || action === 'edit') onDraft({ mode: action, message });
    else if (action === 'copy') void navigator.clipboard?.writeText(message.text).catch(() => undefined);
    else if (window.confirm(t('حذف هذه الرسالة عند الطرفين؟'))) {
      deleteMessage(conversation, message).catch((e) => setError(e instanceof ChatRefused ? e.message : t('تعذر حذف الرسالة.')));
    }
  }

  const reply = message.replyTo;
  return (
    <MessageMenu actions={actions} onAction={act} mine={mine}>
    <div id={`msg-${message.id}`} className={`bubble${mine ? ' mine' : ''}${message.deleted ? ' deleted' : ''}`}>
      {reply && !message.deleted && (
        <button
          type="button"
          className="bubble-quote"
          onClick={() => document.getElementById(`msg-${reply.id}`)?.scrollIntoView({ behavior: 'smooth', block: 'center' })}
        >
          <strong>{reply.senderRole === 'customer' ? t('أنت') : conversation.companyName}</strong>
          <span>{quoted?.deleted ? t('حُذفت هذه الرسالة') : reply.text}</span>
        </button>
      )}
      {message.image && !message.deleted && (
        <button type="button" className="bubble-img" aria-label={t('عرض الصورة')} onClick={() => setZoom(true)}>
          <img src={message.image.src} alt="" width={message.image.width || undefined} height={message.image.height || undefined} loading="lazy" />
        </button>
      )}
      {zoom && message.image && (
        <div className="img-view" role="dialog" aria-label={t('الصورة')} onClick={() => setZoom(false)}>
          <img src={message.image.src} alt="" />
        </div>
      )}
      {message.deleted ? (
        <p className="bubble-gone">{t('حُذفت هذه الرسالة')}</p>
      ) : (
        !(message.image && message.text === IMAGE_ONLY_TEXT) && <p>{message.text}</p>
      )}
      {error && <p className="bubble-error" role="alert">{error}</p>}
      {reporting && <ReportMessage chatId={conversation.id} otherName={conversation.companyName} message={message} onClose={() => setReporting(false)} />}
      <span className="bubble-meta">
        {message.editedAt && !message.deleted && <span>{t('معدّلة')}</span>}
        <span dir="ltr">{timeOf(message.createdAt)}</span>
        {mine && (
          <span className={read ? 'tick read' : 'tick'} role="img" aria-label={message.pending ? t('جارٍ الإرسال') : read ? t('قرأتها الشركة') : t('تم الإرسال')}>
            {message.pending ? '…' : read ? '✓✓' : '✓'}
          </span>
        )}
      </span>
    </div>
    </MessageMenu>
  );
}

function Messages({
  conversation,
  onAway,
  onDraft,
}: {
  conversation: Conversation;
  onAway: (away: boolean) => void;
  onDraft: (draft: Draft) => void;
}) {
  const profile = useAccount();
  const { messages, loaded, failed, hasOlder, loadingOlder, loadOlder } = useMessages(conversation.id);
  const box = useRef<HTMLDivElement>(null);
  const before = useRef({ height: 0, last: '' });
  const nearBottom = useRef(true);
  const items = useMemo(() => messages.map((m) => ({ id: m.id, mine: m.senderRole === 'customer' })), [messages]);
  const jumper = useJumpToLatest(box, items);
  // «رسائل جديدة»: the first message the customer had not seen when the chat
  // opened (fixed then: what arrives while it is open needs no marker).
  const readAtOpen = useRef(conversation.customerLastReadAt);
  const divider = useRef<string | null | undefined>(undefined);
  if (divider.current === undefined && loaded) divider.current = firstUnreadId(messages, 'customer', readAtOpen.current);

  // Older messages keep the reader where they are; a new one follows them down.
  // On opening, the chat starts at the first new message when there is one.
  useLayoutEffect(() => {
    const el = box.current;
    if (!el) return;
    const last = messages[messages.length - 1]?.id ?? '';
    const marker = before.current.height === 0 ? el.querySelector<HTMLElement>('.chat-new') : null;
    if (marker) el.scrollTop += marker.getBoundingClientRect().top - el.getBoundingClientRect().top - 12;
    else if (last === before.current.last && before.current.height > 0) el.scrollTop += el.scrollHeight - before.current.height;
    else if (nearBottom.current || messages[messages.length - 1]?.senderId === profile.id) el.scrollTop = el.scrollHeight;
    before.current = { height: el.scrollHeight, last };
  }, [messages, profile.id]);

  // A short first page may not fill the box, and then nothing could scroll.
  useEffect(() => {
    const el = box.current;
    if (el && hasOlder && !loadingOlder && el.scrollHeight <= el.clientHeight) loadOlder();
  }, [hasOlder, loadingOlder, loadOlder, messages]);

  function onScroll() {
    const el = box.current;
    if (!el) return;
    nearBottom.current = el.scrollHeight - el.scrollTop - el.clientHeight < 120;
    // Reading back through older messages: the item card at the top shrinks.
    onAway(el.scrollHeight - el.scrollTop - el.clientHeight > 240);
    jumper.onScroll();
    if (el.scrollTop < 160 && hasOlder) loadOlder();
  }

  if (failed) return <div className="chat-messages"><ErrorState /></div>;
  if (!loaded) return <div className="chat-messages"><Skeleton height={200} /></div>;
  if (messages.length === 0) return <div className="chat-messages"><div className="empty">{t('لا توجد رسائل بعد. اكتب لبدء المحادثة.')}</div></div>;

  const byId = new Map(messages.map((m) => [m.id, m]));
  let day = '';
  return (
    <div className="chat-messages" ref={box} onScroll={onScroll} role="log" aria-label={t('الرسائل')}>
      {loadingOlder && <div className="pmeta center">{t('جارٍ تحميل الرسائل الأقدم…')}</div>}
      {messages.map((m) => {
        const thisDay = dayLabel(m.createdAt);
        const newDay = thisDay !== day;
        day = thisDay;
        return (
          <div key={m.id} className="bubble-row">
            {newDay && <div className="chat-day">{thisDay}</div>}
            {m.id === divider.current && <div className="chat-new" role="separator">{t('رسائل جديدة')}</div>}
            <Bubble
              message={m}
              conversation={conversation}
              mine={m.senderRole === 'customer'}
              quoted={m.replyTo ? byId.get(m.replyTo.id) : undefined}
              onDraft={onDraft}
            />
          </div>
        );
      })}
      <JumpToLatest show={jumper.show} unseen={jumper.unseen} onJump={jumper.jump} />
    </div>
  );
}

function Composer({ conversation, draft, onDraft }: { conversation: Conversation; draft: Draft; onDraft: (draft: Draft) => void }) {
  const profile = useAccount();
  const [text, setText] = useState('');
  const [sending, setSending] = useState(false);
  const [error, setError] = useState('');
  const input = useRef<HTMLTextAreaElement>(null);
  const saved = useRef('');
  const picker = useRef<HTMLInputElement>(null);
  // A picture chosen to send (already compressed), with its preview.
  const [picture, setPicture] = useState<{ bytes: Uint8Array; width: number; height: number; src: string } | null>(null);
  const [preparing, setPreparing] = useState(false);

  async function choose(file: File | undefined) {
    if (!file) return;
    setError('');
    setPreparing(true);
    try {
      const shrunk = await prepareChatImage(file);
      setPicture({ ...shrunk, src: URL.createObjectURL(new Blob([shrunk.bytes as BlobPart], { type: 'image/jpeg' })) });
    } catch (e) {
      setError(e instanceof ReceiptProblem ? e.message : t('تعذّر تجهيز الصورة.'));
    } finally {
      setPreparing(false);
      if (picker.current) picker.current.value = '';
    }
  }

  function dropPicture() {
    if (picture) URL.revokeObjectURL(picture.src);
    setPicture(null);
  }

  // Editing puts the message's text in the box (and leaving it brings back
  // what was being typed); replying keeps the box as it is.
  useEffect(() => {
    if (draft?.mode === 'edit') {
      saved.current = text;
      setText(draft.message.text);
    }
    if (draft) input.current?.focus();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [draft]);

  function cancel() {
    if (draft?.mode === 'edit') setText(saved.current);
    onDraft(null);
  }

  // The text stays in the box until it has really gone.
  async function send() {
    const message = text.trim();
    if ((!message && !picture) || sending) return;
    setSending(true);
    setError('');
    try {
      if (draft?.mode === 'edit') {
        if (message !== draft.message.text) await editMessage(conversation, draft.message, message);
        setText(saved.current);
      } else {
        await sendMessage(conversation, profile.id, message, draft?.mode === 'reply' ? draft.message : null, picture);
        setText('');
        dropPicture();
      }
      onDraft(null);
    } catch (e) {
      setError(e instanceof ChatRefused ? e.message : t('تعذر إرسال الرسالة. يرجى المحاولة مرة أخرى.'));
    } finally {
      setSending(false);
    }
  }

  function onKey(e: KeyboardEvent) {
    if (e.key === 'Escape' && draft) {
      cancel();
      return;
    }
    if (e.key === 'Enter' && !e.shiftKey && !e.nativeEvent.isComposing) {
      e.preventDefault();
      void send();
    }
  }

  return (
    <div className="chat-composer">
      {error && <div className="error" role="alert">{error}</div>}
      {draft && (
        <div className="chat-draft">
          <span className="grow">
            <strong>
              {draft.mode === 'edit'
                ? t('تعديل الرسالة')
                : t('الرد على {0}', draft.message.senderRole === 'customer' ? t('رسالتك') : conversation.companyName)}
            </strong>
            <span>{replyExcerpt(draft.message.text)}</span>
          </span>
          <button type="button" className="icon-btn" aria-label={t('إلغاء')} onClick={cancel}>✕</button>
        </div>
      )}
      {picture && (
        <div className="chat-picture">
          <img src={picture.src} alt="" />
          <span className="grow pmeta">{t('اكتب تعليقًا (اختياري) ثم أرسل')}</span>
          <button type="button" className="icon-btn" aria-label={t('إزالة الصورة')} onClick={dropPicture}>✕</button>
        </div>
      )}
      <div className="chat-input">
        {draft?.mode !== 'edit' && (
          <>
            <input ref={picker} type="file" accept="image/*" hidden onChange={(e) => void choose(e.target.files?.[0])} />
            <button type="button" className="icon-btn chat-photo" aria-label={t('إرسال صورة')} disabled={preparing || sending} aria-busy={preparing} onClick={() => picker.current?.click()}>
              <Icon d={PATHS.photo} size={20} />
            </button>
          </>
        )}
        <textarea ref={input} rows={1} maxLength={MESSAGE_MAX} placeholder={t('اكتب رسالة')} aria-label={t('اكتب رسالة')} value={text} onChange={(e) => setText(e.target.value)} onKeyDown={onKey} />
        <button className="btn-solid" disabled={sending || preparing || (text.trim() === '' && !picture)} aria-busy={sending} aria-label={sending ? t('جارٍ الإرسال…') : undefined} onClick={send}><BusyLabel busy={sending}>{draft?.mode === 'edit' ? t('حفظ') : t('إرسال')}</BusyLabel></button>
      </div>
    </div>
  );
}

function ChatPanel({ id }: { id: string }) {
  const { conversation, loaded } = useConversation(id);
  const profile = useAccount();
  const block = useChatBlock(profile.id, conversation?.companyId ?? '');
  const { order } = useOrder(conversation?.orderId ?? '');
  const { request } = useServiceRequest(conversation?.serviceRequestId ?? null);
  const location = useLocation();
  const note = (location.state as { note?: string } | null)?.note;
  const unread = conversation !== null && isUnread(conversation);
  // True while the reader is back among older messages (the item card shrinks).
  const [reading, setReading] = useState(false);
  // A reply or an edit the composer is on.
  const [draft, setDraft] = useState<Draft>(null);

  // Keeps the read marker current while the conversation is open.
  useEffect(() => {
    if (unread) void markRead(id);
  }, [id, unread]);

  if (!loaded) return <section className="tile chat-panel"><Skeleton height={300} /></section>;
  if (!conversation) {
    return (
      <section className="tile chat-panel">
        <EmptyState title={t('لم يتم العثور على هذه المحادثة.')}>
          <Link to="/chats" className="pill">{t('المحادثات')}</Link>
        </EmptyState>
      </section>
    );
  }
  // As isChatWorkOpen in the rules: a company's block leaves this one open.
  const workOpen = conversation.orderId
    ? order !== null && order.orderStatus !== 'completed' && order.orderStatus !== 'cancelled'
    : request !== null && !['rejected', 'completed', 'cancelled'].includes(request.status);
  const blocked = customerBlockState(block, workOpen);
  const target = { companyId: conversation.companyId };
  return (
    <section className="tile chat-panel" aria-label={t('محادثة مع {0}', conversation.companyName)}>
      <header className="chat-head">
        <Link to="/chats" className="icon-btn chat-back" aria-label={t('كل المحادثات')}><Icon d={PATHS.arrow} size={18} /></Link>
        <strong className="grow">
          {isInquiry(conversation) || !conversation.companyId
            ? conversation.companyName
            : <Link to={`/company/${conversation.companyId}`}>{conversation.companyName}</Link>}
        </strong>
        <BlockMenu customerId={profile.id} target={target} block={block} name={conversation.companyName} workOpen={workOpen} />
      </header>
      <ChatContext conversation={conversation} compact={reading} />
      {note && <div className="ok-note">{note}</div>}
      <Messages key={conversation.id} conversation={conversation} onAway={setReading} onDraft={setDraft} />
      {blocked !== 'none' && block ? (
        <BlockedBar state={blocked} customerId={profile.id} target={target} block={block} />
      ) : (
        <Composer key={`c-${conversation.id}`} conversation={conversation} draft={draft} onDraft={setDraft} />
      )}
    </section>
  );
}

/** Opens the conversation a "Contact" button asked for, then replaces itself with it. */
/** Opens the chat a «تواصل» button asked for; [opening] stays true until it is ready or refused. */
function useOpenInquiry(): { opening: boolean; error: string } {
  const [params] = useSearchParams();
  const navigate = useNavigate();
  const { products, links, companies, services, loading } = useCatalog();
  const profile = useAccount();
  const [error, setError] = useState('');
  const productId = params.get('product');
  const offerId = params.get('offer');
  const companyId = params.get('company');

  useEffect(() => {
    if ((!productId && !offerId && !companyId) || loading) return;
    let live = true;
    async function open(): Promise<string> {
      if (productId) {
        const product = products.find((p) => p.id === productId);
        if (!product) throw new ChatRefused(t('لا يمكنك مراسلة هذه الشركة الآن.'));
        return openProductInquiry(profile.id, profile.fullName, product);
      }
      if (companyId) {
        const company = companies.find((c) => c.id === companyId);
        if (!company) throw new ChatRefused(t('لا يمكنك مراسلة هذه الشركة الآن.'));
        return openCompanyChat(profile.id, profile.fullName, company);
      }
      const offer = links.find((l) => l.id === offerId);
      const company = companies.find((c) => c.id === offer?.companyId);
      const service = services.find((s) => s.id === offer?.serviceId);
      if (!offer || !company || !service) throw new ChatRefused(t('لا يمكنك مراسلة هذه الشركة الآن.'));
      return openServiceInquiry(profile.id, profile.fullName, offer.id, company.id, company.name, service.name);
    }
    open().then(
      (id) => live && navigate(`/chats/${id}`, { replace: true }),
      (e) => live && setError(e instanceof ChatRefused ? e.message : t('تعذر بدء المحادثة. يرجى المحاولة مرة أخرى.')),
    );
    return () => {
      live = false;
    };
  }, [productId, offerId, companyId, loading, products, links, companies, services, profile, navigate]);

  return { opening: (!!productId || !!offerId || !!companyId) && error === '', error };
}

const Opening = () => (
  <div className="opening" role="status" aria-live="polite">
    <span className="spinner" aria-hidden="true" />
    <span>{t('جارٍ فتح المحادثة مع الشركة…')}</span>
  </div>
);

export function ChatsPage() {
  const { id = '' } = useParams();
  const profile = useAccount();
  const { items, error } = useConversations(profile.id);
  const { opening, error: openError } = useOpenInquiry();
  const conversations = useMemo(() => items ?? [], [items]);
  usePageTitle(t('المحادثات'));

  if (error) return <main className="stack"><ErrorState /></main>;
  if (items === null) return <main className="stack"><Skeleton height={420} /></main>;
  if (opening && !id) return <main className="stack narrow"><Opening /></main>;
  if (items.length === 0 && !id) {
    return (
      <main className="stack narrow">
        <h1 className="page-title">{t('المحادثات')}</h1>
        {openError && <div className="error" role="alert">{openError}</div>}
        <EmptyState title={t('لا توجد محادثات بعد')} message={t('اضغط «تواصل» في صفحة أي منتج أو خدمة، أو اطلب شيئاً، وستظهر محادثتك مع الشركة هنا.')}>
          <Link to="/browse" className="pill">{t('تصفّح المنتجات والخدمات')}</Link>
        </EmptyState>
      </main>
    );
  }

  return (
    <main className={`chat-layout${id ? ' open' : ''}`}>
      <ChatList items={conversations} activeId={id} />
      {id ? (
        <ChatPanel id={id} />
      ) : (
        <section className="tile chat-panel chat-idle">
          {openError ? <div className="error" role="alert">{openError}</div> : <div className="empty">{t('اختر محادثة من القائمة.')}</div>}
        </section>
      )}
    </main>
  );
}
