import { parsePhone } from './phone';

/**
 * A WhatsApp chat with a number, the message already typed: `https://wa.me/<digits>?text=…`.
 * The company's saved phone (`+249912345678`, or an old `0912345678`, taken as
 * Sudanese) is the number; null when it has none, so no dead button is shown.
 */
export function whatsappLink(phone: string | null | undefined, message = ''): string | null {
  const number = parsePhone(phone);
  if (number.national.length < 6) return null;
  const digits = `${number.country.dialCode}${number.national}`;
  return message ? `https://wa.me/${digits}?text=${encodeURIComponent(message)}` : `https://wa.me/${digits}`;
}
