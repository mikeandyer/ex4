import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 查詢結果應包含 {int} 個字型家族
 * @description 驗證查詢結果中的字型家族數量
 * @example
 *   Then 查詢結果應包含 3 個字型家族
 */
Then('查詢結果應包含 {int} 個字型家族', function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不應為空');
  const items = Array.isArray(this.queryResult) ? this.queryResult : (this.queryResult as any)?.data ?? [];
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.strictEqual(items.length, count);
});
