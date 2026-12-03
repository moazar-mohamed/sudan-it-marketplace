import { describe, expect, it } from 'vitest';
import { mapOrder } from './mappers';
import { canRequestCancel, cancelledLines } from './orders';

const order = (over: Record<string, unknown> = {}) =>
  mapOrder('o1', {
    customerId: 'c', companyId: 'co', productId: 'p', productName: 'Router', quantity: 1, unitPrice: 1, productSubtotal: 1,
    installationFee: 0, deliveryFee: 0, totalAmount: 1, orderStatus: 'processing', paymentStatus: 'pending_verification', ...over,
  });

describe('asking to cancel an order', () => {
  it('is open while Processing, waiting or paid, and not while a request waits', () => {
    expect(canRequestCancel(order())).toBe(true);
    expect(canRequestCancel(order({ paymentStatus: 'confirmed' }))).toBe(true);
    expect(canRequestCancel(order({ cancelRequestStatus: 'declined' }))).toBe(true);
    expect(canRequestCancel(order({ cancelRequestStatus: 'pending' }))).toBe(false);
    expect(canRequestCancel(order({ orderStatus: 'out_for_delivery' }))).toBe(false);
  });

  it('reads the request and says why a cancelled order was cancelled', () => {
    expect(order({ cancelRequestStatus: 'pending', cancelRequestNote: 'late' })).toMatchObject({ cancelRequestStatus: 'pending', cancelRequestNote: 'late' });
    expect(cancelledLines(order({ orderStatus: 'cancelled', cancelReason: 'customer_request' }))[0]).toContain('بناءً على طلبك');
  });
});
