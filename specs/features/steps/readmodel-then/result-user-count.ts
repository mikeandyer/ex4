import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含 {int} 位用戶', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const result = this.queryResult as unknown;
  const items = (Array.isArray(result) ? result : ((result as Record<string, unknown>).items ?? result)) as unknown[];
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.strictEqual(items.length, count, `用戶數量應為 ${count}，實際為 ${items.length}`);
});
