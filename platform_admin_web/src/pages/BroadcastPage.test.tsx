// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor, within } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { ConfirmProvider, ToastProvider } from '../components/feedback';
import { I18nProvider } from '../i18n/I18nProvider';
import { en } from '../i18n/dictionary';
import { BroadcastPage } from './BroadcastPage';

const mock = vi.hoisted(() => ({
  send: vi.fn(),
  items: [] as unknown[],
}));
vi.mock('../firebase', () => ({ auth: { currentUser: { uid: 'pa' } }, db: {} }));
vi.mock('../i18n/saveLanguage', () => ({ saveLanguage: vi.fn() }));
vi.mock('../auth/AuthProvider', () => ({
  useAuth: () => ({ state: { status: 'authorized', profile: { uid: 'pa', fullName: 'Amna Admin', email: 'a@x.test' } } }),
}));
vi.mock('../data/broadcasts', async (original) => ({
  ...(await original<typeof import('../data/broadcasts')>()),
  useBroadcasts: () => ({ status: 'ready', items: mock.items }),
  sendBroadcast: (...args: unknown[]) => mock.send(...args),
}));

const renderPage = () =>
  render(
    <I18nProvider>
      <ToastProvider>
        <ConfirmProvider>
          <MemoryRouter>
            <BroadcastPage />
          </MemoryRouter>
        </ConfirmProvider>
      </ToastProvider>
    </I18nProvider>,
  );

const type = (label: string, value: string) => fireEvent.change(screen.getByLabelText(label, { exact: false }), { target: { value } });

beforeEach(() => {
  localStorage.clear();
  localStorage.setItem('platform_admin_locale', 'en');
  mock.items = [];
  mock.send.mockReset().mockResolvedValue({ pushed: true });
});
afterEach(() => cleanup());

describe('the broadcast page', () => {
  it('shows the notification as it will look, and sends it after a confirmation', async () => {
    renderPage();
    fireEvent.change(screen.getByLabelText(en['broadcast.audience']), { target: { value: 'customers' } });
    type(en['broadcast.titleAr'], 'عروض الجمعة');
    type(en['broadcast.bodyAr'], 'خصومات على الراوترات.');
    const preview = screen.getByLabelText(en['broadcast.preview']);
    // No English: English readers see the Arabic, as the relay sends it.
    expect(within(preview).getAllByText('عروض الجمعة')).toHaveLength(2);

    fireEvent.click(screen.getByRole('button', { name: en['broadcast.send'] }));
    const dialog = await screen.findByRole('dialog');
    expect(within(dialog).getByText(/Customers/)).toBeTruthy();
    fireEvent.click(within(dialog).getByRole('button', { name: en['broadcast.send'] }));
    await waitFor(() => expect(mock.send).toHaveBeenCalledTimes(1));
    expect(mock.send.mock.calls[0][0]).toMatchObject({ audience: 'customers', titleAr: 'عروض الجمعة' });
    expect(mock.send.mock.calls[0][1]).toBe('Amna Admin');
    expect(await screen.findByText(en['broadcast.sent'])).toBeTruthy();
  });

  it('says what is missing and sends nothing', async () => {
    renderPage();
    type(en['broadcast.titleAr'], 'عروض');
    type(en['broadcast.link'], 'https://evil.example/');
    fireEvent.click(screen.getByRole('button', { name: en['broadcast.send'] }));
    expect(await screen.findByText(en['broadcast.error.arabic'])).toBeTruthy();
    expect(screen.queryByRole('dialog')).toBeNull();
    expect(mock.send).not.toHaveBeenCalled();
  });

  it('tells the admin when it was saved but the push service did not send it', async () => {
    mock.send.mockResolvedValue({ pushed: false });
    renderPage();
    type(en['broadcast.titleAr'], 'عروض');
    type(en['broadcast.bodyAr'], 'خصومات');
    fireEvent.click(screen.getByRole('button', { name: en['broadcast.send'] }));
    fireEvent.click(within(await screen.findByRole('dialog')).getByRole('button', { name: en['broadcast.send'] }));
    expect(await screen.findByText(en['broadcast.savedNotPushed'])).toBeTruthy();
  });

  it('lists what was sent before, and whether it went out', () => {
    mock.items = [
      { id: 'b1', audience: 'all', titleAr: 'تحديث', bodyAr: 'نسخة جديدة', titleEn: '', bodyEn: '', linkUrl: '', senderName: 'Amna', createdAt: new Date('2026-11-27T10:00:00Z'), sentAt: new Date('2026-11-27T10:00:01Z') },
      { id: 'b2', audience: 'companies', titleAr: 'تنبيه', bodyAr: 'صيانة', titleEn: '', bodyEn: '', linkUrl: '', senderName: 'Amna', createdAt: new Date('2026-11-26T10:00:00Z'), sentAt: null },
    ];
    renderPage();
    expect(screen.getByText('تحديث')).toBeTruthy();
    expect(screen.getByText(en['broadcast.status.sent'])).toBeTruthy();
    expect(screen.getByText(en['broadcast.status.notSent'])).toBeTruthy();
  });
});
