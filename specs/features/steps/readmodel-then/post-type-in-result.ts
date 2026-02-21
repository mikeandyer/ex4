import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含文章類型 {string}', async function (this: CustomWorld, slug: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(slug in data, `查詢結果不包含文章類型 "${slug}"，現有 key: ${Object.keys(data).join(', ')}`);
});
