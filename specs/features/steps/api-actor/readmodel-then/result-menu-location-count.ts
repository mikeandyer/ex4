import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含 {int} 個選單位置', async function (this: CustomWorld, expected: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const list = Array.isArray(this.queryResult) ? this.queryResult : [];
  assert.strictEqual(list.length, expected, `選單位置數量不正確：預期 ${expected}，實際 ${list.length}`);
});
