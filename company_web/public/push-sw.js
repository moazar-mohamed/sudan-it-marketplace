/*
 * Shows the pushes the relay (push_relay/) sends to this browser while no page
 * of the panel is in front, and opens the right page when one is pressed.
 * A plain worker: no library, no caching, and its scope (/push/) holds no page,
 * so it never stands between the panel and the network.
 */

// Where a pressed push leads in the company panel, from what the relay put in its data.
function targetOf(data) {
  // Platform Admin's broadcast: its link (a page of the platform's own sites), else the home page.
  if (data.type === 'platform_broadcast') {
    return /^https:\/\/((company|tech)\.)?sictm\.net(\/[^ ]*)?$/.test(data.link || '') ? data.link : '/';
  }
  if (data.type === 'chat_message' && data.chatId) return `/chats?c=${encodeURIComponent(data.chatId)}`;
  // The dollar rate reminder: the rate is set on the Today page.
  if (data.type === 'usd_rate_reminder') return '/';
  // A message from the job's technician: the order page, its technician conversation open.
  if (data.type === 'job_chat_message' && data.orderId) return `/orders/${encodeURIComponent(data.orderId)}#technician-chat`;
  if (data.type === 'new_review' || data.type === 'review_hidden') return '/reviews';
  if (data.type === 'service_hidden' || data.type === 'service_shown' || data.type === 'service_offer_ended') return '/services';
  if (data.type === 'product_offer_ended') return '/offers';
  if (data.type === 'company_suspended' || data.type === 'company_activated') return '/';
  if (data.serviceRequestId) return '/services';
  if (data.productId) return `/products/${data.productId}`;
  if (data.orderId) return `/orders/${data.orderId}`;
  return '/notifications';
}

self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', (event) => event.waitUntil(self.clients.claim()));

self.addEventListener('push', (event) => {
  let payload = {};
  try {
    payload = event.data ? event.data.json() : {};
  } catch {
    payload = {};
  }
  const notification = payload.notification || {};
  const data = payload.data || {};
  event.waitUntil(
    (async () => {
      // A page of the panel in front shows it its own way (its list, badge and sound).
      const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
      if (windows.some((w) => w.visibilityState === 'visible' && w.focused)) return;
      await self.registration.showNotification(notification.title || 'Sudan ICT Marketplace', {
        body: notification.body || '',
        icon: notification.icon || '/favicon-mark.png',
        badge: '/favicon-mark.png',
        dir: 'auto',
        ...(notification.tag ? { tag: notification.tag, renotify: true } : {}),
        data,
      });
    })(),
  );
});

self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const target = new URL(targetOf(event.notification.data || {}), self.location.origin);
  // A broadcast's link to another of the platform's sites opens in its own tab.
  if (target.origin !== self.location.origin) {
    event.waitUntil(self.clients.openWindow(target.href));
    return;
  }
  const path = target.pathname + target.search + target.hash;
  event.waitUntil(
    (async () => {
      const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
      const open = windows.find((w) => new URL(w.url).origin === self.location.origin);
      if (open) {
        // The open tab moves to the page itself (no reload, nothing typed is lost).
        new BroadcastChannel('push-open').postMessage({ path });
        return open.focus();
      }
      return self.clients.openWindow(path);
    })(),
  );
});
