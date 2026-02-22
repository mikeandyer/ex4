import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// 第 1 筆佈景模式應包含欄位 "content" 不為空
Then('第 {int} 筆佈景模式應包含欄位 {string} 不為空', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = Array.isArray(data) ? data : ((data.items ?? data) as Array<Record<string, unknown>>);
  assert.ok(Array.isArray(items), `查詢結果應為陣列`);
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 筆，無法取第 ${index} 筆`);
  const item = items[index - 1] as Record<string, unknown>;
  assert.ok(field in item, `第 ${index} 筆佈景模式缺少欄位 "${field}"`);
  const value = item[field];
  assert.ok(
    value !== null && value !== undefined && value !== '' && !(Array.isArray(value) && value.length === 0),
    `第 ${index} 筆佈景模式的 "${field}" 不應為空，實際值: ${JSON.stringify(value)}`,
  );
});
