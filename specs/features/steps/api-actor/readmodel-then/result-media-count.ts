import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含 {int} 筆媒體', async function (this: CustomWorld, expected: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const list = Array.isArray(this.queryResult)
    ? this.queryResult
    : Array.isArray(data['items']) ? (data['items'] as unknown[]) : [];
  assert.strictEqual(list.length, expected, `媒體數量不正確：預期 ${expected}，實際 ${list.length}`);
});
