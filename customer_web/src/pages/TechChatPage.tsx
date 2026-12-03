import { useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import type { KeyboardEvent } from 'react';
import { Link, useParams } from 'react-router-dom';
import { EmptyState, ErrorState, Skeleton } from '../components/Bits';
import { BusyLabel } from '../components/BusyLabel';
import { Icon, PATHS } from '../components/Icon';
import { BlockedBar, BlockMenu } from '../components/BlockControls';
import { MessageMenu } from '../components/MessageMenu';
import { ReportMessage } from '../components/ReportMessage';
import { customerBlockState, useChatBlock } from '../data/chatBlocks';
import { JumpToLatest, useJumpToLatest } from '../components/JumpToLatest';
import { PageTitle } from '../components/PageTitle';
import { useAccount } from '../data/DataProvider';
import { formatDate, formatDateTime } from '../data/format';
import { useOrder } from '../data/hooks';
import { shortOrderId } from '../data/orders';
import { markTechChatRead, sendTechChatMessage, TECH_CHAT_MAX, orderWork, requestWork, techChatUnread, useTechChat, useTechChatMessages } from '../data/techChat';
import type { TechChatMessage, TechWork } from '../data/techChat';
import { useServiceRequest } from '../data/serviceRequests';
import { t } from '../i18n';

const timeOf = (d: Date): string => formatDateTime(d).split(' ').slice(1).join(' ');

function Messages({ orderId, technicianName, open }: { orderId: string; technicianName: string; open: boolean }) {
  const { messages, loaded, failed } = useTechChatMessages(orderId);
  const box = useRef<HTMLDivElement>(null);
  const nearBottom = useRef(true);
  const items = useMemo(() => messages.map((m) => ({ id: m.id, mine: m.senderRole === 'customer' })), [messages]);
  const jumper = useJumpToLatest(box, items);
  const [reporting, setReporting] = useState<TechChatMessage | null>(null);

  // The newest message stays in view while the reader is at it (or wrote it);
  // someone reading older ones stays where they are and gets the jump button.
  useLayoutEffect(() => {
    const el = box.current;
    if (el && (nearBottom.current || items[items.length - 1]?.mine)) el.scrollTop = el.scrollHeight;
  }, [items]);

  function onScroll() {
    const el = box.current;
    if (!el) return;
    nearBottom.current = el.scrollHeight - el.scrollTop - el.clientHeight < 120;
    jumper.onScroll();
  }

  if (failed) return <div className="chat-messages"><ErrorState /></div>;
  if (!loaded) return <div className="chat-messages"><Skeleton height={200} /></div>;
  if (messages.length === 0) {
    return (
      <div className="chat-messages">
        <div className="empty">{open ? t('لا توجد رسائل بعد. اكتب للفني لبدء المحادثة.') : t('لم تُكتب رسائل في هذا الطلب.')}</div>
      </div>
    );
  }

  let day = '';
  return (
    <div className="chat-messages" ref={box} onScroll={onScroll} role="log" aria-label={t('الرسائل')}>
      {messages.map((m) => {
        const thisDay = formatDate(m.createdAt);
        const newDay = thisDay !== day;
        day = thisDay;
        const mine = m.senderRole === 'customer';
        return (
          <div key={m.id} className="bubble-row">
            {newDay && <div className="chat-day">{thisDay}</div>}
            <MessageMenu
              mine={mine}
              actions={mine || m.pending ? [] : ['copy', 'report']}
              onAction={(a) => (a === 'report' ? setReporting(m) : void navigator.clipboard?.writeText(m.text).catch(() => undefined))}
            >
            <div className={`bubble${mine ? ' mine' : ''}`}>
              {!mine && <strong className="bubble-name">{m.senderName.trim() || technicianName}</strong>}
              <p>{m.text}</p>
              <span className="bubble-meta">
                <span dir="ltr">{timeOf(m.createdAt)}</span>
                {mine && m.pending && <span className="tick" role="img" aria-label={t('جارٍ الإرسال')}>…</span>}
              </span>
            </div>
            </MessageMenu>
          </div>
        );
      })}
      {reporting && <ReportMessage chatId={orderId} otherName={technicianName} message={reporting} onClose={() => setReporting(null)} />}
      <JumpToLatest show={jumper.show} unseen={jumper.unseen} onJump={jumper.jump} />
    </div>
  );
}

function Composer({ work, exists }: { work: TechWork; exists: boolean }) {
  const profile = useAccount();
  const [text, setText] = useState('');
  const [sending, setSending] = useState(false);
  const [error, setError] = useState('');

  // The text stays in the box until it has really gone.
  async function send() {
    const message = text.trim();
    if (!message || sending) return;
    setSending(true);
    setError('');
    try {
      await sendTechChatMessage(work, profile.id, message, exists);
      setText('');
    } catch (e) {
      setError(e instanceof Error ? e.message : t('تعذر إرسال الرسالة. يرجى المحاولة مرة أخرى.'));
    } finally {
      setSending(false);
    }
  }

  function onKey(e: KeyboardEvent) {
    if (e.key === 'Enter' && !e.shiftKey && !e.nativeEvent.isComposing) {
      e.preventDefault();
      void send();
    }
  }

  return (
    <div className="chat-composer">
      {error && <div className="error" role="alert">{error}</div>}
      <div className="chat-input">
        <textarea rows={1} maxLength={TECH_CHAT_MAX} placeholder={t('اكتب رسالة')} aria-label={t('اكتب رسالة')} value={text} onChange={(e) => setText(e.target.value)} onKeyDown={onKey} />
        <button className="btn-solid" disabled={sending || text.trim() === ''} aria-busy={sending} aria-label={sending ? t('جارٍ الإرسال…') : undefined} onClick={send}>
          <BusyLabel busy={sending}>{t('إرسال')}</BusyLabel>
        </button>
      </div>
    </div>
  );
}

/** The customer's conversation with the technician the company sent for an order. */
export function TechChatPage() {
  const { id = '' } = useParams();
  const { order, loaded } = useOrder(id);
  return <TechChat work={order && orderWork(order)} loaded={loaded} back="/orders" reference={id} />;
}

/** The same for a service request. */
export function RequestTechChatPage() {
  const { id = '' } = useParams();
  const { request, loaded } = useServiceRequest(id);
  return <TechChat work={request && requestWork(request)} loaded={loaded} back="/orders?kind=services" reference={id} />;
}

function TechChat({ work, loaded, back, reference }: { work: TechWork | null; loaded: boolean; back: string; reference: string }) {
  const id = work?.chatId ?? '';
  const profile = useAccount();
  const block = useChatBlock(profile.id, work?.technicianId ?? '');
  const { chat, loaded: chatLoaded } = useTechChat(id);
  const unread = techChatUnread(chat);

  // Keeps the read marker current while the conversation is open.
  useEffect(() => {
    if (id && unread) void markTechChatRead(id);
  }, [id, unread]);

  if (!loaded) return <main className="stack narrow"><Skeleton height={420} /></main>;
  if (!work || work.technicianId === null) {
    return (
      <main className="stack narrow">
        <EmptyState title={work ? t('لم تُسند الشركة فنيًا لهذا الطلب بعد.') : t('تعذر تحميل الطلب')}>
          <Link to={work ? work.path : back} className="pill">{work ? t('العودة إلى الطلب') : t('طلباتي')}</Link>
        </EmptyState>
      </main>
    );
  }

  const name = work.technicianName.trim() || t('الفني');
  const open = work.open;
  const blocked = customerBlockState(block, false);
  const target = { technicianId: work.technicianId };
  return (
    <main className="stack narrow">
      <PageTitle title={t('محادثة مع {0}', name)} />
      <section className="tile chat-panel tech-chat" aria-label={t('محادثة مع {0}', name)}>
        <header className="chat-head">
          <Link to={work.path} className="icon-btn chat-back" style={{ display: 'flex' }} aria-label={t('العودة إلى الطلب')}>
            <Icon d={PATHS.arrow} size={18} />
          </Link>
          <strong className="grow">{name}</strong>
          <span className="pmeta">{t('فني الشركة')}</span>
          <BlockMenu customerId={profile.id} target={target} block={block} name={name} workOpen={open} />
        </header>
        <Link to={work.path} className="chat-context">
          <Icon d={PATHS.box} size={16} />
          <span className="grow">{t('طلب:')} {work.name}</span>
          <span className="pmeta" dir="ltr">#{shortOrderId(reference)}</span>
        </Link>
        <div className="note tech-chat-note">
          {open ? t('الشركة تطّلع على هذه المحادثة، ولا تظهر فيها أرقام الهواتف.') : t('انتهت هذه المحادثة باكتمال الطلب أو إلغائه.')}
        </div>
        <Messages orderId={work.chatId} technicianName={name} open={open} />
        {open && chatLoaded && blocked !== 'none' && block && <BlockedBar state={blocked} customerId={profile.id} target={target} block={block} />}
        {open && chatLoaded && blocked === 'none' && <Composer work={work} exists={chat !== null} />}
      </section>
    </main>
  );
}
