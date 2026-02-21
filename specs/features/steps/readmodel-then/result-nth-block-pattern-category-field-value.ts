import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個區塊模式分類的 {word} 應為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const items = this.queryResult as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const actualIndex = index - 1;
  assert.ok(actualIndex < items.length, `沒有第 ${index} 個區塊模式分類`);
  const actual = items[actualIndex][field];
  assert.strictEqual(String(actual), expected, `第 ${index} 個區塊模式分類的 ${field} 預期 "${expected}"，實際 "${actual}"`);
});
