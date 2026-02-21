import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 menus 應為 {string}', async function (this: CustomWorld, menuId: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const expected = this.ids.get(menuId) ?? menuId;
  assert.strictEqual(String(data.menus), String(expected), `選單項目的 menus 不正確：預期 "${expected}"，實際 "${data.menus}"`);
});
