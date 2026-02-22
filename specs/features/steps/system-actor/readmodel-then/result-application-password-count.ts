import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

/**
 * [事件風暴部位: ReadModel - ListApplicationPasswords]
 * 參考 System-ReadModel-Handler.md
 */
Then('查詢結果應包含 {int} 組應用程式密碼', async function (this: CustomWorld, expectedCount: number) {
  const data = this.queryResult ?? this.lastResult;
  assert.ok(data !== null && data !== undefined, '沒有查詢結果');
  const items = Array.isArray(data) ? data : (data as { items?: unknown[] })?.items ?? [];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  assert.strictEqual(items.length, expectedCount, `應包含 ${expectedCount} 組應用程式密碼，實際 ${items.length} 組`);
});
