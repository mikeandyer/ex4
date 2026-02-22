import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果不應包含區塊類型 {string}', async function (this: CustomWorld, blockTypeName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const found = items.some((item) => item.name === blockTypeName);
  assert.ok(!found, `查詢結果中不應包含區塊類型 "${blockTypeName}"，但該區塊類型存在`);
});
