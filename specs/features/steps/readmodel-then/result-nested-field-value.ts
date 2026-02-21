import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 {word} 應包含欄位 {string} 為 {string}', async function (this: CustomWorld, objectKey: string, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const result = this.queryResult as Record<string, unknown>;
  const nested = result[objectKey] as Record<string, unknown>;
  assert.ok(nested, `查詢結果不包含 "${objectKey}" 欄位`);
  assert.strictEqual(String(nested[field]), expected, `${objectKey}.${field} 應為 "${expected}"`);
});
