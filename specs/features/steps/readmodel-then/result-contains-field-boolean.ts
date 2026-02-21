import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^查詢結果應包含欄位 "([^"]*)" 為 (true|false)$/, async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const expectedBool = expected === 'true';
  assert.strictEqual(data[field], expectedBool, `欄位 "${field}" 不正確：預期 ${expectedBool}，實際 ${data[field]}`);
});
