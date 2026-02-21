import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果不應包含欄位 {string}', async function (this: CustomWorld, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(!(field in data), `查詢結果不應包含欄位 "${field}"，但該欄位存在`);
});
