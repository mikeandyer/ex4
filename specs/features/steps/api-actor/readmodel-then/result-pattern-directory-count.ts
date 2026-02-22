import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含 {int} 筆佈景模式', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  // Support both array response and object with items property
  const items = Array.isArray(data) ? data : ((data.items ?? data) as unknown[]);
  assert.ok(Array.isArray(items), `查詢結果應為陣列，實際型別: ${typeof items}`);
  assert.strictEqual(items.length, count, `佈景模式數量不正確：預期 ${count}，實際 ${items.length}`);
});
