import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果的 categories 應包含 {int} 個分類
 * @description 驗證單一字型集合查詢結果中 categories 陣列的長度
 * @example
 *   Then 查詢結果的 categories 應包含 2 個分類
 */
Then('查詢結果的 categories 應包含 {int} 個分類', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const categories = data.categories as Array<unknown>;
  assert.ok(Array.isArray(categories), 'categories 應為陣列');
  assert.strictEqual(categories.length, count, `categories 數量不正確：預期 ${count}，實際 ${categories.length}`);
});
