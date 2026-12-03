import { describe, expect, it, vi } from 'vitest';

vi.mock('../firebase', () => ({ db: {} }));

import { firstVisitDay, isoDay, readVisitSlot } from './visit';

describe('the visit time', () => {
  it('reads only a real slot', () => {
    expect(readVisitSlot({ date: '2026-12-01', period: 'morning' })).toEqual({ date: '2026-12-01', period: 'morning' });
    expect(readVisitSlot({ date: '2026-12-01', period: 'night' })).toBeNull();
    expect(readVisitSlot({ date: 'tomorrow', period: 'morning' })).toBeNull();
    expect(readVisitSlot('2026-12-01')).toBeNull();
    expect(readVisitSlot(undefined)).toBeNull();
  });

  it('starts from tomorrow, across the end of a month', () => {
    expect(firstVisitDay(new Date(2026, 10, 28, 23, 30))).toBe('2026-11-29');
    expect(firstVisitDay(new Date(2026, 10, 30, 9))).toBe('2026-12-01');
    expect(isoDay(new Date(2027, 0, 5))).toBe('2027-01-05');
  });
});
