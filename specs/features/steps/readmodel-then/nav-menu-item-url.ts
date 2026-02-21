import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 url 應為 {string}', async function (this: CustomWorld, expectedUrl: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.url, expectedUrl, `選單項目的 url 不正確：預期 "${expectedUrl}"，實際 "${data.url}"`);
});
