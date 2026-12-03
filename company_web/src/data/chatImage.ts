import { t } from '../i18n';

// Chat pictures live in the message itself as JPEG bytes (no Storage on this
// plan), so they are shrunk here first: the same method as the site's receipts.

/** Largest original worth trying to decode. */
const MAX_PICKED_BYTES = 25 * 1024 * 1024;
/** (longest side, JPEG quality), from best quality to smallest size. */
const LADDER: readonly [number, number][] = [
  [1280, 70],
  [1280, 55],
  [1024, 55],
  [1024, 45],
  [800, 45],
  [640, 40],
];

export class ImageProblem extends Error {}

const TOO_LARGE = t('ما زالت الصورة كبيرة جدًا بعد الضغط. اختر صورة أصغر.');
const UNREADABLE = t('تعذّرت قراءة هذا الملف كصورة.');

/** [width]×[height] fitted within [longEdge], never enlarged. */
export function fitWithin(width: number, height: number, longEdge: number): { width: number; height: number } {
  const scale = Math.min(1, longEdge / Math.max(width, height));
  return { width: Math.max(1, Math.round(width * scale)), height: Math.max(1, Math.round(height * scale)) };
}

function encode(bitmap: ImageBitmap, longEdge: number, quality: number): Promise<{ blob: Blob; width: number; height: number }> {
  const size = fitWithin(bitmap.width, bitmap.height, longEdge);
  const canvas = document.createElement('canvas');
  canvas.width = size.width;
  canvas.height = size.height;
  const context = canvas.getContext('2d');
  if (!context) return Promise.reject(new ImageProblem(UNREADABLE));
  // JPEG has no transparency: flatten onto white, like a printed receipt.
  context.fillStyle = '#fff';
  context.fillRect(0, 0, size.width, size.height);
  context.drawImage(bitmap, 0, 0, size.width, size.height);
  return new Promise((resolve, reject) => {
    canvas.toBlob(
      (blob) => (blob ? resolve({ blob, ...size }) : reject(new ImageProblem(UNREADABLE))),
      'image/jpeg',
      quality / 100,
    );
  });
}

/** A picture for a chat message: within 400 KB (the rules), aiming for 250 KB. */
export const prepareChatImage = (file: File): Promise<{ bytes: Uint8Array; width: number; height: number }> =>
  shrinkImage(file, 250000, 400000);

/** [file] as a JPEG within [maxBytes], aiming for [targetBytes]; throws ImageProblem. */
async function shrinkImage(file: File, targetBytes: number, maxBytes: number): Promise<{ bytes: Uint8Array; width: number; height: number }> {
  if (file.size === 0) throw new ImageProblem(UNREADABLE);
  if (file.size > MAX_PICKED_BYTES) throw new ImageProblem(TOO_LARGE);
  let bitmap: ImageBitmap;
  try {
    bitmap = await createImageBitmap(file, { imageOrientation: 'from-image' });
  } catch {
    throw new ImageProblem(UNREADABLE);
  }
  try {
    let result: Awaited<ReturnType<typeof encode>> | null = null;
    for (const [longEdge, quality] of LADDER) {
      result = await encode(bitmap, longEdge, quality);
      if (result.blob.size <= targetBytes) break;
    }
    if (!result || result.blob.size > maxBytes) throw new ImageProblem(TOO_LARGE);
    return {
      bytes: new Uint8Array(await result.blob.arrayBuffer()),
      width: result.width,
      height: result.height,
    };
  } finally {
    bitmap.close();
  }
}
