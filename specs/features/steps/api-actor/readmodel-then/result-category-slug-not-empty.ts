import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Handler: ReadModel-Then-Handler — 驗證分類 response 的 slug 不為空
Then('分類的 slug 不為空', async function (this: CustomWorld) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const slug = data.slug;
  assert.ok(slug, 'slug 不應為空');
});
