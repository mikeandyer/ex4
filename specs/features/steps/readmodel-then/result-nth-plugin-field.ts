import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('第 {int} 個外掛的 {word} 應為 {string}', async function (this: CustomWorld, index: number, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(items.length >= index, `查詢結果只有 ${items.length} 個外掛，無法取第 ${index} 個`);
  const plugin = items[index - 1];
  const actual = plugin[field];
  assert.strictEqual(String(actual), expected, `第 ${index} 個外掛的 ${field} 預期 "${expected}"，實際 "${actual}"`);
});
