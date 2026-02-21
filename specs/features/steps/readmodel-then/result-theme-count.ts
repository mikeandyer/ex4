import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('查詢結果應包含 {int} 個佈景主題', async function (this: CustomWorld, expectedCount: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as unknown[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  assert.strictEqual(items.length, expectedCount, `佈景主題數量不正確：預期 ${expectedCount}，實際 ${items.length}`);
});
