import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含 {int} 組應用程式密碼', async function (this: CustomWorld, expectedCount: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as unknown[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  assert.strictEqual(items.length, expectedCount, `應包含 ${expectedCount} 組應用程式密碼，實際 ${items.length} 組`);
});
