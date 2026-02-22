import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 第 {int} 個字型集合應包含欄位 {string} 為 {string}
 * @description 驗證列表中第 N 個字型集合的指定欄位等於預期值
 * @example
 *   Then 第 1 個字型集合應包含欄位 "slug" 為 "google-fonts"
 */
Then('第 {int} 個字型集合應包含欄位 {string} 為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = Array.isArray(data) ? data : (Array.isArray(data['items']) ? data['items'] : data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const actualIndex = index - 1;
  assert.ok(actualIndex < items.length, `沒有第 ${index} 個字型集合`);
  const actual = (items[actualIndex] as Record<string, unknown>)[field];
  assert.strictEqual(String(actual), expected, `第 ${index} 個字型集合的 ${field} 預期 "${expected}"，實際 "${actual}"`);
});
