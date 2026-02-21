import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 object 應為 {string}', async function (this: CustomWorld, expectedObject: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.object, expectedObject, `選單項目的 object 不正確：預期 "${expectedObject}"，實際 "${data.object}"`);
});
