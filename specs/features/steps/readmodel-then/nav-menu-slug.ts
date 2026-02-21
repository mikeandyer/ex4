import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導覽選單的 slug 應為 {string}', async function (this: CustomWorld, expectedSlug: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.slug, expectedSlug, `導覽選單的 slug 不正確：預期 "${expectedSlug}"，實際 "${data.slug}"`);
});
