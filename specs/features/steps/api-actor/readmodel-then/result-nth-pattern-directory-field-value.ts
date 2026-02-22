import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// 第 1 筆佈景模式應包含欄位 "title" 為 "Hero Section"
Then('第 {int} 筆佈景模式應包含欄位 {string} 為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = Array.isArray(data) ? data : ((data.items ?? data) as Array<Record<string, unknown>>);
  assert.ok(Array.isArray(items), `查詢結果應為陣列`);
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 筆，無法取第 ${index} 筆`);
  const item = items[index - 1] as Record<string, unknown>;
  assert.ok(field in item, `第 ${index} 筆佈景模式缺少欄位 "${field}"`);
  assert.strictEqual(String(item[field]), expected, `第 ${index} 筆佈景模式的 "${field}" 不正確：預期 "${expected}"，實際 "${item[field]}"`);
});

// 第 1 筆佈景模式應包含欄位 "viewport_width" 為 1200 (numeric)
Then('第 {int} 筆佈景模式應包含欄位 {string} 為 {int}', async function (this: CustomWorld, index: number, field: string, expected: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = Array.isArray(data) ? data : ((data.items ?? data) as Array<Record<string, unknown>>);
  assert.ok(Array.isArray(items), `查詢結果應為陣列`);
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 筆，無法取第 ${index} 筆`);
  const item = items[index - 1] as Record<string, unknown>;
  assert.ok(field in item, `第 ${index} 筆佈景模式缺少欄位 "${field}"`);
  assert.strictEqual(Number(item[field]), expected, `第 ${index} 筆佈景模式的 "${field}" 不正確：預期 ${expected}，實際 ${item[field]}`);
});
