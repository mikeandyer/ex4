import { When, Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: ReadModel-Then-Handler — 驗證分類 response 的字串欄位值
// 匹配：分類的 taxonomy 應為 "category"、分類的 description 應為 ""、分類的 slug 應為 "..."
// 注意：若欄位值為 symbolic ID（如 parent 為 "CAT-01"），需透過 this.ids 解析
Then('分類的 {word} 應為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const actual = data[field];
  const resolvedExpected = this.ids.get(expected) ?? expected;
  assert.strictEqual(String(actual ?? ''), resolvedExpected);
});
