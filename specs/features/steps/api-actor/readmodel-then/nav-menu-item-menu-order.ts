import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目的 menu_order 應為 {int}', async function (this: CustomWorld, expectedOrder: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.menu_order, expectedOrder, `選單項目的 menu_order 不正確：預期 ${expectedOrder}，實際 ${data.menu_order}`);
});
