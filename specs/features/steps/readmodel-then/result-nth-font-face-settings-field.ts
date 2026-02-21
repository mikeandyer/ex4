import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 第 {int} 個字型面的 font_face_settings 應包含 {string}
 * @description 驗證列表查詢結果中第 N 個字型面的 font_face_settings 包含指定欄位（僅檢查存在性）。
 *   index 為 1-based。
 * @example
 *   Then 第 1 個字型面的 font_face_settings 應包含 "src"
 */
Then('第 {int} 個字型面的 font_face_settings 應包含 {string}', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不存在');
  const items = Array.isArray(this.queryResult)
    ? this.queryResult
    : ((this.queryResult as any)?.data ?? (this.queryResult as any)?.items ?? []);
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  assert.ok(index >= 1 && index <= items.length, `index ${index} 超出範圍（共 ${items.length} 個）`);
  const item = items[index - 1] as any;
  const settings = item?.font_face_settings ?? item;
  assert.ok(settings !== undefined && settings !== null, `第 ${index} 個字型面的 font_face_settings 不存在`);
  assert.ok(field in settings, `font_face_settings 缺少欄位 "${field}"`);
});
