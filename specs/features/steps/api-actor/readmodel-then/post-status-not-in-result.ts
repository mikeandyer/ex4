import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果不應包含文章狀態 {string}', async function (this: CustomWorld, slug: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(!(slug in data), `查詢結果不應包含文章狀態 "${slug}"，但該 key 存在`);
});
