import { useState } from 'react';
import { displayPhone } from '../data/phone';
import type { PaymentAccount } from '../data/types';
import { t } from '../i18n';

/** A company's payment account, with buttons that copy its numbers. */
export function AccountCard({ account }: { account: PaymentAccount }) {
  const [copied, setCopied] = useState('');
  function copy(text: string, label: string) {
    void navigator.clipboard?.writeText(text).then(() => {
      setCopied(label);
      setTimeout(() => setCopied(''), 2000);
    });
  }
  return (
    <article className="tile account">
      <strong>{account.bankName}</strong>
      {account.accountName && <div className="kv"><span className="pmeta">{t('اسم الحساب')}</span><span>{account.accountName}</span></div>}
      <div className="kv">
        <span className="pmeta">{t('رقم الحساب / MBAN')}</span>
        <span dir="ltr">{account.accountNumber}</span>
        <button type="button" className="link-btn" onClick={() => copy(account.accountNumber, t('رقم الحساب'))}>{t('نسخ')}</button>
      </div>
      {account.phoneNumber && (
        <div className="kv">
          <span className="pmeta">{t('رقم الهاتف المعرّف')}</span>
          <span dir="ltr">{displayPhone(account.phoneNumber)}</span>
          <button type="button" className="link-btn" onClick={() => copy(account.phoneNumber, t('رقم الهاتف'))}>{t('نسخ')}</button>
        </div>
      )}
      {copied && <div className="ok-text" role="status">{t('تم نسخ')}{' '}{copied}</div>}
    </article>
  );
}
