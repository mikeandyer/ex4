import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 {word} 不為空', async function (this: CustomWorld, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const value = data[field];
  assert.ok(
    value !== null && value !== undefined && value !== '',
    `查詢結果的 "${field}" 不應為空，實際值為 ${JSON.stringify(value)}`
  );
});
