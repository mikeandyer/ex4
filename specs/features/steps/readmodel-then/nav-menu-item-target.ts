import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 target 應為 {string}', async function (this: CustomWorld, expectedTarget: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.target, expectedTarget, `選單項目的 target 不正確：預期 "${expectedTarget}"，實際 "${data.target}"`);
});
