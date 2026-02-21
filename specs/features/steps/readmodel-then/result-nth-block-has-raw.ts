import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 個區塊的 title 應包含 raw 欄位', async function (this: CustomWorld, index: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 筆，無法取第 ${index} 筆`);
  const block = items[index - 1];
  const title = block.title as Record<string, unknown>;
  assert.ok(title && 'raw' in title, `第 ${index} 個區塊的 title 應包含 raw 欄位`);
});
