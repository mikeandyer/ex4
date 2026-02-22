import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('查詢結果應包含 {int} 個標籤', async function (this: CustomWorld, expectedCount: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as unknown;
  const items = Array.isArray(data) ? data : (data as Record<string, unknown>)?.items ?? data;
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  assert.strictEqual((items as unknown[]).length, expectedCount, `標籤數量不正確：預期 ${expectedCount}，實際 ${(items as unknown[]).length}`);
});
