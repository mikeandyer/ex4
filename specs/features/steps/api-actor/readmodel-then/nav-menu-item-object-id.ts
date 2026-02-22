import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 object_id 應為 {string}', async function (this: CustomWorld, objectId: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const expected = this.ids.get(objectId) ?? objectId;
  assert.strictEqual(String(data.object_id), String(expected), `選單項目的 object_id 不正確：預期 "${expected}"，實際 "${data.object_id}"`);
});
