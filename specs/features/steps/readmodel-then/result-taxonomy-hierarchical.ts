import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('查詢結果中 {string} 的 hierarchical 應為 {word}', async function (this: CustomWorld, taxonomySlug: string, expectedValue: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const result = this.queryResult as Record<string, Record<string, unknown>>;
  const taxonomy = result[taxonomySlug];
  assert.ok(taxonomy, `找不到分類法 '${taxonomySlug}'`);
  assert.strictEqual(taxonomy['hierarchical'], expectedValue === 'true', `hierarchical 不正確`);
});
