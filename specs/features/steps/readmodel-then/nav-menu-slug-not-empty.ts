import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單的 slug 不為空', async function (this: CustomWorld) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(data.slug !== null && data.slug !== undefined && data.slug !== '', '導覽選單的 slug 不應為空');
});
