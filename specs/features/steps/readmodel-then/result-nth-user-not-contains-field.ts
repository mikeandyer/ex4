import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 位用戶不應包含欄位 {string}', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const result = this.queryResult as unknown;
  const items = (Array.isArray(result) ? result : ((result as Record<string, unknown>).items ?? result)) as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const item = items[index - 1];
  assert.ok(item, `查詢結果沒有第 ${index} 位用戶`);
  assert.ok(!(field in item), `第 ${index} 位用戶不應包含欄位 "${field}"`);
});
