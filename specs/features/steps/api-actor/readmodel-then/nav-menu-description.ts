import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單的 description 應為 {string}', async function (this: CustomWorld, expectedDescription: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.description, expectedDescription, `導覽選單的 description 不正確：預期 "${expectedDescription}"，實際 "${data.description}"`);
});
