import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, userName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const userId = this.ids.get(userName);
  assert.ok(userId, `找不到用戶 "${userName}" 的 ID`);
  assert.strictEqual(String(data.author), String(userId), `author 不正確：預期 ${userId}，實際 ${data.author}`);
});
