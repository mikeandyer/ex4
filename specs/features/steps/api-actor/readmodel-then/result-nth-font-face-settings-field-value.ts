import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 第 {int} 個字型面的 font_face_settings 應包含 {string} 為 {string}
 * @description 驗證列表查詢結果中第 N 個字型面的 font_face_settings 內指定欄位等於預期值。
 *   index 為 1-based。
 * @example
 *   Then 第 1 個字型面的 font_face_settings 應包含 "fontFamily" 為 "Open Sans"
 *   Then 第 1 個字型面的 font_face_settings 應包含 "fontStyle" 為 "normal"
 *   Then 第 1 個字型面的 font_face_settings 應包含 "fontWeight" 為 "400"
 *   Then 第 1 個字型面的 font_face_settings 應包含 "fontDisplay" 為 "swap"
 */
Then('第 {int} 個字型面的 font_face_settings 應包含 {string} 為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不存在');
  const items = Array.isArray(this.queryResult)
    ? this.queryResult
    : ((this.queryResult as any)?.data ?? (this.queryResult as any)?.items ?? []);
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  assert.ok(index >= 1 && index <= items.length, `index ${index} 超出範圍（共 ${items.length} 個）`);
  const item = items[index - 1] as any;
  const settings = item?.font_face_settings ?? item;
  assert.ok(settings !== undefined && settings !== null, `第 ${index} 個字型面的 font_face_settings 不存在`);
  assert.strictEqual(String(settings[field]), expected, `font_face_settings.${field} 預期 "${expected}"，實際 "${settings[field]}"`);
});
