import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 type 應為 {string}', async function (this: CustomWorld, expectedType: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.type, expectedType, `選單項目的 type 不正確：預期 "${expectedType}"，實際 "${data.type}"`);
});
