import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 title rendered 應為 {string}', async function (this: CustomWorld, expectedTitle: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const title = data.title as Record<string, unknown>;
  assert.ok(title !== null && typeof title === 'object', '選單項目的 title 應為物件');
  assert.strictEqual(title.rendered, expectedTitle, `選單項目的 title.rendered 不正確：預期 "${expectedTitle}"，實際 "${title.rendered}"`);
});
