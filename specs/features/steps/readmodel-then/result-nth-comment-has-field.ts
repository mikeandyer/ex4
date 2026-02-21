import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果中第 {int} 則留言應包含 {word} 欄位
 * @handler ReadModel-Then-Handler
 * @description 驗證查詢結果列表中第 N 則留言包含指定欄位
 *              用於驗證 edit context 下回傳了額外欄位（如 author_email）
 */
Then('查詢結果中第 {int} 則留言應包含 {word} 欄位', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = Array.isArray(this.queryResult)
    ? this.queryResult
    : (this.queryResult as any)?.items ?? this.queryResult;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(index >= 1 && index <= items.length, `索引 ${index} 超出範圍（共 ${items.length} 則）`);

  const comment = items[index - 1] as any;
  assert.ok(field in comment, `第 ${index} 則留言應包含 '${field}' 欄位`);
});
