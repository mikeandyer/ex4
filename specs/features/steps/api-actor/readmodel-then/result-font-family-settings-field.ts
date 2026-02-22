import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 查詢結果的 font_family_settings 應包含 {string}
 * @description 驗證單一字型家族查詢結果的 font_family_settings 包含指定欄位（僅檢查存在性）
 * @example
 *   Then 查詢結果的 font_family_settings 應包含 "fontFamily"
 *   Then 查詢結果的 font_family_settings 應包含 "preview"
 */
Then('查詢結果的 font_family_settings 應包含 {string}', function (this: CustomWorld, field: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不應為空');
  const data = this.queryResult as any;
  const settings = data?.font_family_settings ?? data;
  assert.ok(settings !== undefined && settings !== null, '查詢結果應包含 font_family_settings');
  assert.ok(field in settings, `font_family_settings 應包含欄位 "${field}"`);
});
