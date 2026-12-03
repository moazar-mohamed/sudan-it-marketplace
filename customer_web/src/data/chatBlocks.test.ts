import { describe, expect, it } from 'vitest';
import { customerBlockState } from './chatBlocks';

describe('customerBlockState', () => {
  it('says who closed the conversation', () => {
    expect(customerBlockState(null, false)).toBe('none');
    expect(customerBlockState({ byCustomer: false, byCompany: false }, false)).toBe('none');
    expect(customerBlockState({ byCustomer: true, byCompany: true }, true)).toBe('mine');
    expect(customerBlockState({ byCustomer: false, byCompany: true }, false)).toBe('theirs');
  });

  it("leaves an open order's conversation open when the company blocked", () => {
    expect(customerBlockState({ byCustomer: false, byCompany: true }, true)).toBe('none');
  });
});
