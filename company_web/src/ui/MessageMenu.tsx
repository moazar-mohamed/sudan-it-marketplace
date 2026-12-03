import { useEffect, useRef, useState } from 'react';
import type { ReactNode } from 'react';
import { t } from '../i18n';

export type MessageAction = 'reply' | 'copy' | 'edit' | 'delete' | 'report';

/**
 * A message's tools, hidden until wanted: a long press (phone) or a right
 * click, or the small «⋯» button that shows on hover (computer). The menu
 * offers only what this reader may do with this message.
 */
export function MessageMenu({
  actions,
  onAction,
  mine,
  children,
}: {
  actions: MessageAction[];
  onAction: (action: MessageAction) => void;
  mine: boolean;
  children: ReactNode;
}) {
  const [open, setOpen] = useState(false);
  const holder = useRef<HTMLDivElement>(null);
  const hold = useRef<number | null>(null);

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

  const stopHold = () => {
    if (hold.current !== null) window.clearTimeout(hold.current);
    hold.current = null;
  };

  if (actions.length === 0) return <>{children}</>;

  const LABELS: Record<MessageAction, string> = {
    reply: t('رد'),
    copy: t('نسخ'),
    edit: t('تعديل'),
    delete: t('حذف'),
    report: t('إبلاغ'),
  };

  return (
    <div
      ref={holder}
      className={`msg-tools${mine ? ' mine' : ''}${open ? ' open' : ''}`}
      onContextMenu={(e) => {
        e.preventDefault();
        setOpen(true);
      }}
      onPointerDown={(e) => {
        if (e.pointerType !== 'touch') return;
        stopHold();
        hold.current = window.setTimeout(() => setOpen(true), 450);
      }}
      onPointerUp={stopHold}
      onPointerMove={stopHold}
      onPointerCancel={stopHold}
    >
      {children}
      <button type="button" className="msg-more" aria-label={t('خيارات الرسالة')} aria-expanded={open} onClick={() => setOpen((o) => !o)}>⋯</button>
      {open && (
        <div className="msg-menu" role="menu">
          {actions.map((a) => (
            <button
              key={a}
              type="button"
              role="menuitem"
              className={a === 'delete' || a === 'report' ? 'danger' : undefined}
              onClick={() => {
                setOpen(false);
                onAction(a);
              }}
            >
              {LABELS[a]}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}
