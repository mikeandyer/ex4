import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果應包含 {int} 則留言
 * @handler ReadModel-Then-Handler
 * @description 驗證查詢結果中的留言數量
 */
Then('查詢結果應包含 {int} 則留言', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = Array.isArray(this.queryResult)
    ? this.queryResult
    : (this.queryResult as any)?.items ?? this.queryResult;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.strictEqual(items.length, count, `留言數量不正確：預期 ${count}，實際 ${items.length}`);
});
