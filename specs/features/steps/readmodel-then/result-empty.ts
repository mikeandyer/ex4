import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應為空', async function (this: CustomWorld) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as unknown[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  assert.strictEqual(items.length, 0, `查詢結果應為空，但實際包含 ${items.length} 個項目`);
});
