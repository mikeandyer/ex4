import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個小工具的 {word} 不為空', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  assert.ok(Array.isArray(this.queryResult), '查詢結果應為陣列');
  const item = (this.queryResult as Record<string, unknown>[])[index - 1];
  assert.ok(item, `查詢結果沒有第 ${index} 個小工具`);
  const value = item[field];
  assert.ok(value !== null && value !== undefined && value !== '', `第 ${index} 個小工具的 ${field} 不應為空`);
});
