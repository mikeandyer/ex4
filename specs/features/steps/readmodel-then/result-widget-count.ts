import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含 {int} 個小工具', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  assert.ok(Array.isArray(this.queryResult), '查詢結果應為陣列');
  assert.strictEqual((this.queryResult as unknown[]).length, count, `小工具數量應為 ${count}`);
});
