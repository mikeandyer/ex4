import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 variations 不應為空', async function (this: CustomWorld) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(data.variations, '查詢結果不包含 variations 欄位');
  const variations = data.variations as unknown[];
  assert.ok(Array.isArray(variations) && variations.length > 0, `variations 應不為空，但實際為 ${JSON.stringify(variations)}`);
});
