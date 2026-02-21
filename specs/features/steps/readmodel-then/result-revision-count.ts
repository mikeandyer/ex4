import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含 {int} 筆修訂版本', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.strictEqual(items.length, count, `修訂版本數量不正確：預期 ${count}，實際 ${items.length}`);
});
