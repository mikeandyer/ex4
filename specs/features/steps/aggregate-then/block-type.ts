import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('區塊的 type 應為 {string}', async function (this: CustomWorld, expectedType: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.type, expectedType, `區塊的 type 應為 '${expectedType}'，實際為 '${data.type}'`);
});
