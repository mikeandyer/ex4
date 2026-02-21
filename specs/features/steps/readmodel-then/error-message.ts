import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('錯誤訊息應為 {string}', async function (this: CustomWorld, expectedMessage: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const actual = data.message ?? data.code;
  assert.strictEqual(String(actual), expectedMessage, `錯誤訊息不正確：預期 "${expectedMessage}"，實際 "${actual}"`);
});
