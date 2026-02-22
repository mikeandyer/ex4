import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 第 {int} 個字型家族的 font_family_settings 應包含 {string}
 * @description 驗證列表查詢結果中第 N 個字型家族的 font_family_settings 包含指定欄位（僅檢查存在性）
 * @example
 *   Then 第 1 個字型家族的 font_family_settings 應包含 "fontFamily"
 *   Then 第 1 個字型家族的 font_family_settings 應包含 "preview"
 */
Then('第 {int} 個字型家族的 font_family_settings 應包含 {string}', function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不應為空');
  const items = Array.isArray(this.queryResult)
    ? this.queryResult as any[]
    : ((this.queryResult as any)?.data ?? (this.queryResult as any)?.items ?? []);
  assert.ok(Array.isArray(items) && items.length >= index, `查詢結果應至少包含 ${index} 個項目`);
  const item = items[index - 1];
  assert.ok(item !== undefined && item !== null, `第 ${index} 個字型家族不應為空`);
  const settings = item?.font_family_settings ?? item;
  assert.ok(settings !== undefined && settings !== null, `第 ${index} 個字型家族應包含 font_family_settings`);
  assert.ok(field in settings, `font_family_settings 應包含欄位 "${field}"`);
});
