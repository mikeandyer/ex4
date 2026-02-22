import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果的第 {int} 個字型家族應包含 {string} 為 {string}
 * @description 驗證單一字型集合查詢結果中 font_families 陣列內第 N 個字型家族的指定欄位值
 * @example
 *   Then 查詢結果的第 1 個字型家族應包含 "name" 為 "Open Sans"
 *   Then 查詢結果的第 1 個字型家族應包含 "fontFamily" 為 "'Open Sans', sans-serif"
 */
Then('查詢結果的第 {int} 個字型家族應包含 {string} 為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const fontFamilies = Array.isArray(data['font_families']) ? data['font_families'] : [];
  const actualIndex = index - 1;
  assert.ok(actualIndex < fontFamilies.length, `沒有第 ${index} 個字型家族`);
  const item = fontFamilies[actualIndex] as Record<string, unknown>;
  const actual = item[field];
  assert.strictEqual(String(actual), expected, `第 ${index} 個字型家族的 ${field} 預期 "${expected}"，實際 "${actual}"`);
});
