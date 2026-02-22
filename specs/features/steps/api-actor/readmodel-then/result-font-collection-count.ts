import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果應包含 {int} 個字型集合
 * @description 驗證查詢結果中字型集合的數量
 * @example
 *   Then 查詢結果應包含 2 個字型集合
 */
Then('查詢結果應包含 {int} 個字型集合', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = Array.isArray(data) ? data : (Array.isArray(data['items']) ? data['items'] : data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.strictEqual(items.length, count, `字型集合數量不正確：預期 ${count}，實際 ${items.length}`);
});
