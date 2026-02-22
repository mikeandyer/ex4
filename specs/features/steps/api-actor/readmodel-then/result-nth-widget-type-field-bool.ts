import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(/^第 (\d+) 個小工具類型的 (\S+) 應為 (true|false)$/, async function (this: CustomWorld, indexStr: string, field: string, expectedStr: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  const item = items[Number(indexStr) - 1];
  assert.ok(item, `查詢結果沒有第 ${indexStr} 個小工具類型`);
  const expected = expectedStr === 'true';
  assert.strictEqual(item[field], expected, `第 ${indexStr} 個小工具類型的 ${field} 應為 ${expected}`);
});
