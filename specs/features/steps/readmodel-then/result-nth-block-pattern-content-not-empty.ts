import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 個區塊模式的 content 不為空', async function (this: CustomWorld, index: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 筆，無法取第 ${index} 筆`);
  const item = items[index - 1];
  assert.ok(
    item.content !== null && item.content !== undefined && String(item.content).trim() !== '',
    `第 ${index} 個區塊模式的 content 不應為空，實際值: "${item.content}"`,
  );
});
