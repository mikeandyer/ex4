import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('外掛的 {word} 應為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const actual = data[field];
  assert.strictEqual(String(actual), expected, `外掛的 ${field} 預期 "${expected}"，實際 "${actual}"`);
});
