import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個小工具的 {word} 應為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  assert.ok(Array.isArray(this.queryResult), '查詢結果應為陣列');
  const item = (this.queryResult as Record<string, unknown>[])[index - 1];
  assert.ok(item, `查詢結果沒有第 ${index} 個小工具`);
  assert.strictEqual(String(item[field]), expected, `第 ${index} 個小工具的 ${field} 應為 "${expected}"`);
});
