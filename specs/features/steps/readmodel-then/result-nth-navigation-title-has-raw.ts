import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 個導航的 title 應包含 raw 欄位', async function (this: CustomWorld, index: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const actualIndex = index - 1;
  assert.ok(actualIndex >= 0 && actualIndex < items.length, `索引 ${index} 超出範圍（共 ${items.length} 個）`);
  const item = items[actualIndex];
  const title = item.title as Record<string, unknown>;
  assert.ok(title !== null && typeof title === 'object', `第 ${index} 個導航的 title 應為物件`);
  assert.ok('raw' in title, `第 ${index} 個導航的 title 應包含 raw 欄位`);
});
