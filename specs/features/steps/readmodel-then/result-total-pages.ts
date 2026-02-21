import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 total_pages 應為 {int}', async function (this: CustomWorld, expected: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.strictEqual(Number(data.total_pages), expected, `total_pages 不正確：預期 ${expected}，實際 ${data.total_pages}`);
});
