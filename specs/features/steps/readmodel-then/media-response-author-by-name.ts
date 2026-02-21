import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('媒體的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, authorName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const authorDbId = this.ids.get(authorName);
  assert.ok(authorDbId, `找不到用戶 "${authorName}" 的 ID，請先建立用戶`);
  assert.strictEqual(String(data['author']), authorDbId, `媒體的 author 不正確：預期用戶 "${authorName}" 的 ID (${authorDbId})，實際 "${data['author']}"`);
});
