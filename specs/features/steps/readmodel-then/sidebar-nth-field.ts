import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個側邊欄應包含欄位 {string} 為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = data.items as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果應包含 items 陣列');
  assert.ok(items.length >= index, `結果只有 ${items.length} 個，無法取第 ${index} 個`);
  const item = items[index - 1];
  assert.strictEqual(String(item[field]), expected, `第 ${index} 個側邊欄的 "${field}" 預期 "${expected}"，實際 "${item[field]}"`);
});

Then('第 {int} 個側邊欄應包含欄位 {string} 不為空', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = data.items as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果應包含 items 陣列');
  assert.ok(items.length >= index, `結果只有 ${items.length} 個，無法取第 ${index} 個`);
  const item = items[index - 1];
  assert.ok(item[field] !== undefined && item[field] !== null && item[field] !== '', `第 ${index} 個側邊欄的 "${field}" 不應為空`);
});

Then('第 {int} 個側邊欄應包含欄位 {string}', async function (this: CustomWorld, index: number, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = data.items as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果應包含 items 陣列');
  assert.ok(items.length >= index, `結果只有 ${items.length} 個，無法取第 ${index} 個`);
  const item = items[index - 1];
  assert.ok(field in item, `第 ${index} 個側邊欄缺少欄位 "${field}"`);
});
