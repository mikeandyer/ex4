import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應為空陣列', async function (this: CustomWorld) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const result = this.queryResult;
  assert.ok(Array.isArray(result), `查詢結果應為陣列，但實際為 ${typeof result}`);
  assert.strictEqual((result as unknown[]).length, 0, `查詢結果應為空陣列，但實際包含 ${(result as unknown[]).length} 個項目`);
});
