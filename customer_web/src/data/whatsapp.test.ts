import { describe, expect, it } from 'vitest';
import { whatsappLink } from './whatsapp';

describe('a WhatsApp link to a company', () => {
  it('uses the saved international number', () => {
    expect(whatsappLink('+249912345678')).toBe('https://wa.me/249912345678');
  });

  it('reads an old local number as Sudanese', () => {
    expect(whatsappLink('0912345678')).toBe('https://wa.me/249912345678');
  });

  it('carries the typed message', () => {
    expect(whatsappLink('+249912345678', 'مرحباً')).toBe(`https://wa.me/249912345678?text=${encodeURIComponent('مرحباً')}`);
  });

  it('is null without a number', () => {
    expect(whatsappLink('')).toBeNull();
    expect(whatsappLink(undefined)).toBeNull();
    expect(whatsappLink('12')).toBeNull();
  });
});
