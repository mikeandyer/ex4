import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 supports 應包含 {string}', async function (this: CustomWorld, supportName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(data.supports, '查詢結果不包含 supports 欄位');
  const supports = data.supports as Record<string, unknown>;
  assert.ok(supportName in supports, `supports 不包含 "${supportName}"，目前有: ${Object.keys(supports).join(', ')}`);
});
