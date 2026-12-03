import { useEffect, useRef, useState } from 'react';
import { setCustomerBlock } from '../data/chatBlocks';
import type { BlockTarget, ChatBlock } from '../data/chatBlocks';
import { t } from '../i18n';

/** The «⋮» menu of a conversation: blocks the other side, or undoes it. */
export function BlockMenu({
  customerId,
  target,
  block,
  name,
  workOpen,
}: {
  customerId: string;
  target: BlockTarget;
  block: ChatBlock | null;
  name: string;
  /** An order or request of this conversation is not over yet. */
  workOpen: boolean;
}) {
  const [open, setOpen] = useState(false);
  const holder = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (!open) return;
    const close = (e: Event) => {
      if (!holder.current?.contains(e.target as Node)) setOpen(false);
    };
    const esc = (e: KeyboardEvent) => e.key === 'Escape' && setOpen(false);
    document.addEventListener('pointerdown', close);
    document.addEventListener('keydown', esc);
    return () => {
      document.removeEventListener('pointerdown', close);
      document.removeEventListener('keydown', esc);
    };
  }, [open]);

  if (!block) return null;

  function toggle() {
    setOpen(false);
    if (!block) return;
    if (!block.byCustomer) {
      const lines = [
        t('هل تريد حظر {0}؟', name),
        t('لن يستطيع أي منكما مراسلة الآخر. تبقى الرسائل السابقة ظاهرة، ويمكنك إلغاء الحظر في أي وقت.'),
        ...(workOpen ? [t('طلبك مستمر، وقد يتم التواصل معك بالهاتف.')] : []),
      ];
      if (!window.confirm(lines.join('\n\n'))) return;
    }
    setCustomerBlock(customerId, target, block, !block.byCustomer).catch(() => window.alert(t('تعذر حفظ التغيير. يرجى المحاولة مرة أخرى.')));
  }

  return (
    <div className="block-menu" ref={holder}>
      <button type="button" className="icon-btn" aria-label={t('خيارات المحادثة')} aria-expanded={open} onClick={() => setOpen((o) => !o)}>⋮</button>
      {open && (
        <div className="msg-menu" role="menu">
          <button type="button" role="menuitem" className={block.byCustomer ? undefined : 'danger'} onClick={toggle}>
            {block.byCustomer ? t('إلغاء الحظر') : t('حظر')}
          </button>
        </div>
      )}
    </div>
  );
}

/** Takes the composer's place in a conversation that is closed by a block. */
export function BlockedBar({
  state,
  customerId,
  target,
  block,
}: {
  state: 'mine' | 'theirs';
  customerId: string;
  target: BlockTarget;
  block: ChatBlock;
}) {
  const [error, setError] = useState('');
  return (
    <div className="chat-composer chat-blocked">
      {error && <div className="error" role="alert">{error}</div>}
      <p>{state === 'mine' ? t('لقد حظرت هذا الطرف.') : t('لا يمكن الإرسال في هذه المحادثة.')}</p>
      {state === 'mine' && (
        <button
          type="button"
          className="btn-line"
          onClick={() => {
            setError('');
            setCustomerBlock(customerId, target, block, false).catch(() => setError(t('تعذر حفظ التغيير. يرجى المحاولة مرة أخرى.')));
          }}
        >
          {t('إلغاء الحظر')}
        </button>
      )}
    </div>
  );
}
