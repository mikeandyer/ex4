import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 attributes 應包含 {string}', async function (this: CustomWorld, attributeName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(data.attributes, '查詢結果不包含 attributes 欄位');
  const attributes = data.attributes as Record<string, unknown>;
  assert.ok(attributeName in attributes, `attributes 不包含 "${attributeName}"，目前有: ${Object.keys(attributes).join(', ')}`);
});
