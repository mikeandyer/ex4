import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 筆區塊應包含欄位 {string} 不為空', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 筆，無法取第 ${index} 筆`);
  const item = items[index - 1];
  assert.ok(
    item[field] !== null && item[field] !== undefined && String(item[field]).trim() !== '',
    `第 ${index} 筆區塊的 ${field} 不應為空，實際值: "${item[field]}"`,
  );
});
