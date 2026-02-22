import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step 第 {int} 個字型集合應包含欄位 {string}
 * @description 驗證列表中第 N 個字型集合包含指定欄位（不檢查值）
 * @example
 *   Then 第 1 個字型集合應包含欄位 "font_families"
 */
Then('第 {int} 個字型集合應包含欄位 {string}', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = Array.isArray(data) ? data : (Array.isArray(data['items']) ? data['items'] : data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const actualIndex = index - 1;
  assert.ok(actualIndex < items.length, `沒有第 ${index} 個字型集合`);
  const item = items[actualIndex] as Record<string, unknown>;
  assert.ok(field in item, `第 ${index} 個字型集合應包含欄位 "${field}"，實際欄位：${Object.keys(item).join(', ')}`);
});
