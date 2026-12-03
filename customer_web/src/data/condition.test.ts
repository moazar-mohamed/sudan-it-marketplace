import { describe, expect, it } from 'vitest';
import { conditionLabel, warrantyLabel } from './format';
import { mapProduct } from './mappers';

describe('condition and warranty', () => {
  it('names the condition, new when not set', () => {
    expect(conditionLabel(undefined)).toBe('جديد');
    expect(conditionLabel('used')).toBe('مستعمل');
    expect(conditionLabel('refurbished')).toBe('مجدّد');
  });

  it('writes the warranty in years or months, nothing when none', () => {
    expect(warrantyLabel(0)).toBe('');
    expect(warrantyLabel(12)).toBe('ضمان سنة');
    expect(warrantyLabel(24)).toBe('ضمان سنتين');
    expect(warrantyLabel(36)).toBe('ضمان 3 سنوات');
    expect(warrantyLabel(6)).toBe('ضمان 6 أشهر');
    expect(warrantyLabel(18)).toBe('ضمان 18 شهرًا');
  });

  it('reads them from a product, ignoring anything out of range', () => {
    expect(mapProduct('p', { name: 'x', condition: 'used', warrantyMonths: 12 })).toMatchObject({ condition: 'used', warrantyMonths: 12 });
    expect(mapProduct('p', { name: 'x', condition: 'broken', warrantyMonths: 500 })).toMatchObject({ condition: 'new', warrantyMonths: 0 });
  });
});
