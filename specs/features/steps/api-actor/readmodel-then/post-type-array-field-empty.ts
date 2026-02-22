import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// 查詢結果中 "page" 的 taxonomies 應為空陣列
Then('查詢結果中 {string} 的 {word} 應為空陣列', async function (this: CustomWorld, slug: string, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, Record<string, unknown>>;
  const entry = data[slug];
  assert.ok(entry !== undefined, `查詢結果中找不到 "${slug}"`);
  const arr = entry[field];
  assert.ok(Array.isArray(arr), `"${slug}" 的 ${field} 應為陣列，實際型別: ${typeof arr}`);
  assert.strictEqual(arr.length, 0, `"${slug}" 的 ${field} 應為空陣列，實際: ${JSON.stringify(arr)}`);
});
