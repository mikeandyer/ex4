import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('分頁結果的 total 應為 {int}', async function (this: CustomWorld, expected: number) {
  const data = this.queryResult ?? this.lastResult;
  assert.ok(data, '沒有查詢結果');
  const result = data as { total?: number };
  assert.strictEqual(result.total, expected, `分頁結果的 total 預期 ${expected}，實際 ${result.total}`);
});
