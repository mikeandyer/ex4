import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: ReadModel-Then-Handler — 驗證分類 response 的名稱
Then('分類的名稱應為 {string}', async function (this: CustomWorld, expectedName: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const actual = data.name;
  assert.strictEqual(actual, expectedName);
});
