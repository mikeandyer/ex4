import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 位用戶的名稱應為 {string}', async function (this: CustomWorld, index: number, expectedName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const result = this.queryResult as unknown;
  const items = (Array.isArray(result) ? result : ((result as Record<string, unknown>).items ?? result)) as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const item = items[index - 1];
  assert.ok(item, `查詢結果沒有第 ${index} 位用戶`);
  assert.strictEqual(String(item['name']), expectedName, `第 ${index} 位用戶的名稱應為 "${expectedName}"`);
});
