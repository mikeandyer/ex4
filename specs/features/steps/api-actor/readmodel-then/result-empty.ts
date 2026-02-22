import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應為空', async function (this: CustomWorld) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const result = this.queryResult;
  if (Array.isArray(result)) {
    assert.strictEqual(result.length, 0, `查詢結果應為空，但實際包含 ${result.length} 個項目`);
  } else if (typeof result === 'object') {
    const keys = Object.keys(result as object);
    assert.strictEqual(keys.length, 0, `查詢結果應為空物件，但實際包含 ${keys.length} 個鍵`);
  } else {
    assert.fail(`查詢結果不是陣列或物件：${typeof result}`);
  }
});
