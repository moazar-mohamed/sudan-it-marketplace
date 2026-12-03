import { describe, expect, it } from 'vitest';
import { EMPTY_BROADCAST, broadcastProblem, type BroadcastDraft } from './broadcasts';

const draft = (extra: Partial<BroadcastDraft> = {}): BroadcastDraft => ({
  ...EMPTY_BROADCAST,
  titleAr: 'عروض الجمعة',
  bodyAr: 'خصومات على الراوترات حتى الأحد.',
  ...extra,
});

describe('what stops a broadcast (the same as firestore.rules)', () => {
  it('Arabic alone is enough; English is both texts or neither', () => {
    expect(broadcastProblem(draft())).toBeNull();
    expect(broadcastProblem(draft({ titleEn: 'Friday offers', bodyEn: 'Router discounts.' }))).toBeNull();
    expect(broadcastProblem(draft({ titleEn: 'Friday offers' }))).toBe('broadcast.error.english');
    expect(broadcastProblem(draft({ bodyEn: 'Router discounts.' }))).toBe('broadcast.error.english');
  });

  it('needs the Arabic title and text', () => {
    expect(broadcastProblem(draft({ titleAr: '  ' }))).toBe('broadcast.error.arabic');
    expect(broadcastProblem(draft({ bodyAr: '' }))).toBe('broadcast.error.arabic');
  });

  it('keeps the texts short', () => {
    expect(broadcastProblem(draft({ titleAr: 'x'.repeat(66) }))).toBe('broadcast.error.titleLong');
    expect(broadcastProblem(draft({ bodyAr: 'x'.repeat(241) }))).toBe('broadcast.error.bodyLong');
    expect(broadcastProblem(draft({ titleAr: 'x'.repeat(65), bodyAr: 'x'.repeat(240) }))).toBeNull();
  });

  it('a link leads only to the platform\'s own sites', () => {
    expect(broadcastProblem(draft({ linkUrl: 'https://sictm.net/offers' }))).toBeNull();
    expect(broadcastProblem(draft({ linkUrl: 'https://company.sictm.net/' }))).toBeNull();
    expect(broadcastProblem(draft({ linkUrl: 'https://sictm.net' }))).toBeNull();
    expect(broadcastProblem(draft({ linkUrl: 'http://sictm.net/' }))).toBe('broadcast.error.link');
    expect(broadcastProblem(draft({ linkUrl: 'https://sictm.net.evil.example/' }))).toBe('broadcast.error.link');
    expect(broadcastProblem(draft({ linkUrl: 'https://evil.example/' }))).toBe('broadcast.error.link');
  });
});
