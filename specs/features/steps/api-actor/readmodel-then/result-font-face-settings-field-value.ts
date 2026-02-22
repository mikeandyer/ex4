import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果的 font_face_settings 應包含 {string} 為 {string}
 * @description 驗證單一字型面查詢結果的 font_face_settings 內指定欄位等於預期值。
 *   用於 GET 單一字型面 或 POST 建立字型面回傳的結果。
 * @example
 *   Then 查詢結果的 font_face_settings 應包含 "fontFamily" 為 "Open Sans"
 *   Then 查詢結果的 font_face_settings 應包含 "fontStyle" 為 "italic"
 *   Then 查詢結果的 font_face_settings 應包含 "fontWeight" 為 "700"
 *   Then 查詢結果的 font_face_settings 應包含 "fontDisplay" 為 "swap"
 *   Then 查詢結果的 font_face_settings 應包含 "fontStretch" 為 "condensed"
 *   Then 查詢結果的 font_face_settings 應包含 "unicodeRange" 為 "U+0-FF"
 */
Then('查詢結果的 font_face_settings 應包含 {string} 為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不存在');
  const data = this.queryResult as any;
  const settings = data?.font_face_settings ?? data;
  assert.ok(settings !== null && settings !== undefined, 'font_face_settings 不存在');
  assert.strictEqual(String(settings[field]), expected, `font_face_settings.${field} 預期 "${expected}"，實際 "${settings[field]}"`);
});
