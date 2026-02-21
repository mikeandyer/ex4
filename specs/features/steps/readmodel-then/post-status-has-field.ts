import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中 {string} 應包含欄位 {string}', async function (this: CustomWorld, slug: string, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, Record<string, unknown>>;
  const entry = data[slug];
  assert.ok(entry !== undefined, `查詢結果中找不到 "${slug}"`);
  assert.ok(field in entry, `"${slug}" 不包含欄位 "${field}"，現有欄位: ${Object.keys(entry).join(', ')}`);
});
