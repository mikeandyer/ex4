import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章的 type 應為 {string}', async function (this: CustomWorld, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(data.type, expected, `type 不正確：預期 ${expected}，實際 ${data.type}`);
});
