import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('分頁結果的 totalPages 應為 {int}', async function (this: CustomWorld, expected: number) {
  const data = this.queryResult ?? this.lastResult;
  assert.ok(data, '沒有查詢結果');
  const result = data as { totalPages?: number };
  assert.strictEqual(result.totalPages, expected, `分頁結果的 totalPages 預期 ${expected}，實際 ${result.totalPages}`);
});
