import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應允許存取', async function (this: CustomWorld) {
  const data = this.queryResult ?? this.lastResult;
  assert.ok(data, '沒有查詢結果');
  const obj = data as Record<string, unknown>;
  const allowed = obj.allowed ?? obj.allowAccess;
  assert.strictEqual(allowed, true, '查詢結果應允許存取');
});
