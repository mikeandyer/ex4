import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果不應包含用戶 {string}', async function (this: CustomWorld, param1: string) {
  const result = this.lastResult as Record<string, unknown> | null;
  if (!result) throw new Error('No query result');
  const userIds = (result['userIds'] ?? []) as string[];
  const expectedId = this.ids.get(param1) ?? param1;
  assert.ok(!userIds.includes(expectedId), `Expected userIds not to contain ${param1} (${expectedId}), got ${JSON.stringify(userIds)}`);
});
