import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 widgets 應包含 {int} 個小工具', async function (this: CustomWorld, expected: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const widgets = data.widgets as unknown[];
  assert.ok(Array.isArray(widgets), '查詢結果的 widgets 應為陣列');
  assert.strictEqual(widgets.length, expected, `預期 ${expected} 個小工具，實際 ${widgets.length} 個`);
});
