/*
 * Shows the pushes the relay (push_relay/) sends to this browser while no page
 * of the site is in front, and opens the right page when one is pressed.
 * A plain worker: no library, no caching, and its scope (/push/) holds no page,
 * so it never stands between the site and the network.
 */

// Where a pressed push leads, from what the relay put in its data.
function targetOf(data) {
  // Platform Admin's broadcast: its link (a page of the platform's own sites), else the home page.
  if (data.type === 'platform_broadcast') {
    return /^https:\/\/((company|tech)\.)?sictm\.net(\/[^ ]*)?$/.test(data.link || '') ? data.link : '/';
  }
  if (data.type === 'chat_message' && data.chatId) return `/chats/${data.chatId}`;
  if (data.type === 'customer_tech_chat_message' && data.orderId) {
    // A service request's conversation: svc__{request}__{technician}.
    if (data.orderId.startsWith('svc__')) return `/requests/${encodeURIComponent(data.orderId.split('__')[1])}/technician`;
    return `/orders/${encodeURIComponent(data.orderId)}/technician`;
  }
  // "A company now serves your city": that company's page.
  if (data.type === 'city_announcement' && data.companyId) return `/company/${encodeURIComponent(data.companyId)}`;
  if (data.applicationId) return '/join-company';
  if (data.reportId) return '/reports';
  if (data.serviceRequestId) return `/requests/${data.serviceRequestId}`;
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
      // A page of the site in front shows it its own way (its list and badge update live).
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
