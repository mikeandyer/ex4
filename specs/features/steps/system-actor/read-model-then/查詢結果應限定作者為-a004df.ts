import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應限定作者為 {string}', async function (this: CustomWorld, param1: string) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const restrictToAuthorId = result['restrictToAuthorId'] as string | undefined;
  const expectedId = this.ids.get(param1) ?? param1;
  assert.ok(restrictToAuthorId, `Expected restrictToAuthorId to be set`);
  assert.strictEqual(restrictToAuthorId, expectedId, `Expected restrictToAuthorId to be ${param1} (${expectedId}), got ${restrictToAuthorId}`);
});
