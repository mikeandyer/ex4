import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * @step Then 第 {int} 個字型家族應包含欄位 {string} 為 {int}
 * @description 驗證列表查詢結果中第 N 個字型家族指定欄位的整數值
 * @example
 *   Then 第 1 個字型家族應包含欄位 "theme_json_version" 為 3
 */
Then(/^第 (\d+) 個字型家族應包含欄位 "([^"]*)" 為 (\d+)$/, function (this: CustomWorld, index: string, field: string, expected: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '查詢結果不應為空');
  const items = Array.isArray(this.queryResult)
    ? this.queryResult as any[]
    : ((this.queryResult as any)?.data ?? (this.queryResult as any)?.items ?? []);
  const idx = Number(index);
  assert.ok(Array.isArray(items) && items.length >= idx, `查詢結果應至少包含 ${idx} 個項目`);
  const item = items[idx - 1];
  assert.ok(item !== undefined && item !== null, `第 ${idx} 個字型家族不應為空`);
  assert.strictEqual(Number(item[field]), Number(expected));
});
