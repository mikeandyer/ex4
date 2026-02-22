import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// 查詢結果應包含欄位 "taxonomies" 為空陣列
Then('查詢結果應包含欄位 {string} 為空陣列', async function (this: CustomWorld, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(field in data, `查詢結果不包含欄位 "${field}"`);
  const arr = data[field];
  assert.ok(Array.isArray(arr), `欄位 "${field}" 應為陣列，實際型別: ${typeof arr}`);
  assert.strictEqual(arr.length, 0, `欄位 "${field}" 應為空陣列，實際: ${JSON.stringify(arr)}`);
});
