import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('所有結果的 type 應為 {string}', async function (this: CustomWorld, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = data.items as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果應包含 items 陣列');
  for (let i = 0; i < items.length; i++) {
    assert.strictEqual(String(items[i].type), expected, `第 ${i + 1} 筆的 type 預期 "${expected}"，實際 "${items[i].type}"`);
  }
});

Then('所有結果的 subtype 應為 {string}', async function (this: CustomWorld, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = data.items as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果應包含 items 陣列');
  for (let i = 0; i < items.length; i++) {
    assert.strictEqual(String(items[i].subtype), expected, `第 ${i + 1} 筆的 subtype 預期 "${expected}"，實際 "${items[i].subtype}"`);
  }
});
