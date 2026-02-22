import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('查詢結果不應包含分類法 {string}', async function (this: CustomWorld, taxonomySlug: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const result = this.queryResult as Record<string, unknown>;
  assert.ok(!(taxonomySlug in result), `查詢結果不應包含分類法 '${taxonomySlug}'`);
});
