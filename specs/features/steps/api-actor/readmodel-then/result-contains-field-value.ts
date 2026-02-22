import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含欄位 {string} 為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const actualValue = String(data[field]);
  // Accept raw match first (display names, slugs, etc.); fall back to ids-resolved match
  if (actualValue !== expected) {
    const resolvedExpected = this.ids.get(expected) ?? expected;
    assert.strictEqual(actualValue, resolvedExpected, `欄位 "${field}" 不正確：預期 "${resolvedExpected}"，實際 "${actualValue}"`);
  }
});
