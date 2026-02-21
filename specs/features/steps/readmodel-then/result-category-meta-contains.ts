import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: ReadModel-Then-Handler — 驗證分類 response 的 meta 包含指定鍵值
Then(/^分類的 meta 應包含 "([^"]*)" 為 "([^"]*)"$/, async function (this: CustomWorld, metaKey: string, metaValue: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const meta = data.meta as Record<string, unknown>;
  assert.ok(meta !== null && meta !== undefined, 'meta 欄位不存在');
  assert.strictEqual(String(meta[metaKey]), metaValue);
});
