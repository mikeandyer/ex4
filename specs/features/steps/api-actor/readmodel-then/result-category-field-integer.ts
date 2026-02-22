import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: ReadModel-Then-Handler — 驗證分類 response 的整數欄位值
// 匹配：分類的 count 應為 0、分類的 parent 應為 0
Then(/^分類的 (\w+) 應為 (\d+)$/, async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const actual = data[field];
  assert.strictEqual(Number(actual), Number(expected));
});
