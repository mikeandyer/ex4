import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: ReadModel-Then-Handler — 驗證第 N 個分類的名稱（1-based index）
Then('第 {int} 個分類的名稱應為 {string}', async function (this: CustomWorld, index: number, expectedName: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as unknown;
  const items = Array.isArray(data) ? data : (data as Record<string, unknown>)?.items ?? (data as Record<string, unknown>)?.data ?? data;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const actualIndex = index - 1;
  assert.ok(actualIndex >= 0 && actualIndex < (items as unknown[]).length, `索引 ${index} 超出範圍`);
  const item = (items as Record<string, unknown>[])[actualIndex];
  assert.strictEqual(item.name, expectedName);
});
