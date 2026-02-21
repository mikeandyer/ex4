import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 第 {int} 則留言的 {word} 應為 {string}
 * @handler ReadModel-Then-Handler
 * @description 驗證查詢結果中第 N 則留言的指定欄位值
 *              用於驗證排序、篩選後的結果內容（如 author_name, type 等）
 */
Then('第 {int} 則留言的 {word} 應為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = Array.isArray(this.queryResult)
    ? this.queryResult
    : (this.queryResult as any)?.items ?? this.queryResult;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(index >= 1 && index <= items.length, `索引 ${index} 超出範圍（共 ${items.length} 則）`);

  const comment = items[index - 1] as any;
  const actual = comment[field];
  assert.strictEqual(String(actual), expected, `第 ${index} 則留言的 ${field} 不正確：預期 "${expected}"，實際 "${actual}"`);
});
