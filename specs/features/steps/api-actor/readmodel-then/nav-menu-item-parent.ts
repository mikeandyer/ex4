import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 parent 應為 {string}', async function (this: CustomWorld, parentId: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const expectedId = this.ids.get(parentId) ?? parentId;
  assert.strictEqual(String(data.parent), String(expectedId), `選單項目的 parent 不正確：預期 "${expectedId}"，實際 "${data.parent}"`);
});
