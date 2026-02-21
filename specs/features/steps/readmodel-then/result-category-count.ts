import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: ReadModel-Then-Handler — 驗證分類列表筆數
Then('查詢結果應包含 {int} 個分類', async function (this: CustomWorld, count: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as unknown;
  const items = Array.isArray(data) ? data : (data as Record<string, unknown>)?.items ?? (data as Record<string, unknown>)?.data ?? data;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.strictEqual((items as unknown[]).length, count, `分類數量不正確：預期 ${count}，實際 ${(items as unknown[]).length}`);
});
