import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 個區塊模式分類應包含欄位 {string}', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const items = this.queryResult as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const actualIndex = index - 1;
  assert.ok(actualIndex < items.length, `沒有第 ${index} 個區塊模式分類`);
  assert.ok(field in items[actualIndex], `第 ${index} 個區塊模式分類應包含欄位 "${field}"，實際欄位：${Object.keys(items[actualIndex]).join(', ')}`);
});
