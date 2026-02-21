import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^文章的 sticky 應為 (true|false)$/, async function (this: CustomWorld, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const expectedBool = expected === 'true';
  assert.strictEqual(data.sticky, expectedBool, `sticky 不正確：預期 ${expectedBool}，實際 ${data.sticky}`);
});
