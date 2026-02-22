import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// 查詢結果中 "post" 的 taxonomies 應包含 "category"
Then('查詢結果中 {string} 的 {word} 應包含 {string}', async function (this: CustomWorld, slug: string, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, Record<string, unknown>>;
  const entry = data[slug];
  assert.ok(entry !== undefined, `查詢結果中找不到 "${slug}"`);
  const arr = entry[field];
  assert.ok(Array.isArray(arr), `"${slug}" 的 ${field} 應為陣列，實際型別: ${typeof arr}`);
  assert.ok(
    arr.includes(expected),
    `"${slug}" 的 ${field} 不包含 "${expected}"，實際: ${JSON.stringify(arr)}`,
  );
});
