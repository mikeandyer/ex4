import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('用戶的 {word} 應為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const result = this.queryResult as Record<string, unknown>;
  assert.strictEqual(String(result[field]), expected, `用戶的 ${field} 應為 "${expected}"`);
});
