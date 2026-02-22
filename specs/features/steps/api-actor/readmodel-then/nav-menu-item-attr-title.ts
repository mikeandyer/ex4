import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 attr_title 應為 {string}', async function (this: CustomWorld, expectedAttrTitle: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.attr_title, expectedAttrTitle, `選單項目的 attr_title 不正確：預期 "${expectedAttrTitle}"，實際 "${data.attr_title}"`);
});
