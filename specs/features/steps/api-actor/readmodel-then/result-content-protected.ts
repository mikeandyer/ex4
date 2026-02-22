import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^查詢結果的 content 的 protected 應為 (true|false)$/, async function (this: CustomWorld, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const content = data.content as Record<string, unknown>;
  assert.ok(content, 'content 欄位不存在');
  const expectedBool = expected === 'true';
  assert.strictEqual(content.protected, expectedBool, `content.protected 不正確：預期 ${expectedBool}，實際 ${content.protected}`);
});
