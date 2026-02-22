import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 查詢結果的 font_family_settings 應包含 {string} 為 {string}
 * @description 驗證單一字型家族查詢結果的 font_family_settings 內指定欄位值
 * @example
 *   Then 查詢結果的 font_family_settings 應包含 "name" 為 "Open Sans"
 *   Then 查詢結果的 font_family_settings 應包含 "slug" 為 "open-sans"
 */
Then('查詢結果的 font_family_settings 應包含 {string} 為 {string}', function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不應為空');
  const data = this.queryResult as any;
  const settings = data?.font_family_settings ?? data;
  assert.ok(settings !== undefined && settings !== null, '查詢結果應包含 font_family_settings');
  assert.strictEqual(String(settings?.[field]), expected);
});
