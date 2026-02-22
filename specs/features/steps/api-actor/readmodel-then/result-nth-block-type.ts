import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個區塊的 type 應為 {string}', async function (this: CustomWorld, index: number, expectedType: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 筆，無法取第 ${index} 筆`);
  const block = items[index - 1];
  assert.strictEqual(block.type, expectedType, `第 ${index} 個區塊的 type 不正確：預期 "${expectedType}"，實際 "${block.type}"`);
});
