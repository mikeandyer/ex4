import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章的 slug 不為空', async function (this: CustomWorld) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(typeof data.slug === 'string' && data.slug.length > 0, 'slug 不應為空');
});
