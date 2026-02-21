import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個導航的 type 應為 {string}', async function (this: CustomWorld, index: number, expectedType: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const actualIndex = index - 1;
  assert.ok(actualIndex >= 0 && actualIndex < items.length, `索引 ${index} 超出範圍（共 ${items.length} 個）`);
  const item = items[actualIndex];
  assert.strictEqual(item.type, expectedType, `第 ${index} 個導航的 type 不正確：預期 "${expectedType}"，實際 "${item.type}"`);
});
