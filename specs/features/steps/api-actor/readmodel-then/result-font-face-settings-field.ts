import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 查詢結果的 font_face_settings 應包含 {string}
 * @description 驗證單一字型面查詢結果的 font_face_settings 包含指定欄位（僅檢查存在性）。
 *   用於 GET 單一字型面 或 POST 建立字型面回傳的結果。
 * @example
 *   Then 查詢結果的 font_face_settings 應包含 "src"
 *   Then 查詢結果的 font_face_settings 應包含 "preview"
 */
Then('查詢結果的 font_face_settings 應包含 {string}', async function (this: CustomWorld, field: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不存在');
  const data = this.queryResult as any;
  const settings = data?.font_face_settings ?? data;
  assert.ok(settings !== null && settings !== undefined, 'font_face_settings 不存在');
  assert.ok(field in settings, `font_face_settings 缺少欄位 "${field}"`);
});
