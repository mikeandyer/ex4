import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 個外掛不應包含欄位 {string}', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 個外掛，無法取第 ${index} 個`);
  const plugin = items[index - 1];
  assert.ok(!(field in plugin), `第 ${index} 個外掛不應包含欄位 "${field}"，但該欄位存在`);
});
