import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果的 font_families 應包含 {int} 個字型家族
 * @description 驗證單一字型集合查詢結果中 font_families 陣列的長度
 * @example
 *   Then 查詢結果的 font_families 應包含 3 個字型家族
 */
Then('查詢結果的 font_families 應包含 {int} 個字型家族', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const fontFamilies = Array.isArray(data['font_families']) ? data['font_families'] : [];
  assert.strictEqual(fontFamilies.length, count, `font_families 數量不正確：預期 ${count}，實際 ${fontFamilies.length}`);
});
