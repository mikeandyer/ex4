import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果不應限定作者', async function (this: CustomWorld) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const restrictToAuthorId = result['restrictToAuthorId'];
  assert.strictEqual(restrictToAuthorId, undefined, `Expected restrictToAuthorId to be undefined, got ${restrictToAuthorId}`);
});
