import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含 {int} 個側邊欄', async function (this: CustomWorld, expected: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = data.items as unknown[];
  assert.ok(Array.isArray(items), '查詢結果應包含 items 陣列');
  assert.strictEqual(items.length, expected, `預期 ${expected} 個側邊欄，實際 ${items.length} 個`);
});
