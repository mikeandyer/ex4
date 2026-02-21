import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含欄位 {string} 為 {int}', async function (this: CustomWorld, field: string, expected: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(Number(data[field]), expected, `欄位 "${field}" 不正確：預期 ${expected}，實際 ${data[field]}`);
});
