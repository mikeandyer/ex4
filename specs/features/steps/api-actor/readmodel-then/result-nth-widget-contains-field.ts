import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 個小工具應包含欄位 {string}', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  assert.ok(Array.isArray(this.queryResult), '查詢結果應為陣列');
  const item = (this.queryResult as Record<string, unknown>[])[index - 1];
  assert.ok(item, `查詢結果沒有第 ${index} 個小工具`);
  assert.ok(field in item, `第 ${index} 個小工具不包含欄位 "${field}"`);
});
