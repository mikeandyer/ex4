import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含欄位 {string} 為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  // Try to resolve the expected value as a logical ID first (e.g. "PAGE-001"); fall back to the raw string
  const resolvedExpected = this.ids.get(expected) ?? expected;
  assert.strictEqual(String(data[field]), resolvedExpected, `欄位 "${field}" 不正確：預期 "${resolvedExpected}"，實際 "${data[field]}"`);
});
