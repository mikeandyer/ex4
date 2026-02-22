import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果應包含 {int} 個字型面
 * @description 驗證查詢結果中的字型面數量。
 *   queryResult 的結構可能是 { items: [...] } 或直接是陣列。
 * @example
 *   Then 查詢結果應包含 3 個字型面
 *   Then 查詢結果應包含 0 個字型面
 */
Then('查詢結果應包含 {int} 個字型面', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不存在');
  const items = Array.isArray(this.queryResult)
    ? this.queryResult
    : ((this.queryResult as any)?.data ?? (this.queryResult as any)?.items ?? []);
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  assert.strictEqual(items.length, count, `預期 ${count} 個字型面，實際 ${items.length} 個`);
});
