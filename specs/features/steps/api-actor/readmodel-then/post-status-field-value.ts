import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

// Covers both string and boolean values:
// 查詢結果中 "publish" 的 name 應為 "Published"
// 查詢結果中 "publish" 的 public 應為 true
// 查詢結果中 "publish" 的 date_floating 應為 false
Then('查詢結果中 {string} 的 {word} 應為 {string}', async function (this: CustomWorld, slug: string, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, Record<string, unknown>>;
  const statusData = data[slug];
  assert.ok(statusData !== undefined, `查詢結果中找不到 "${slug}"`);
  // Coerce boolean string values
  const expectedVal: unknown = expected === 'true' ? true : expected === 'false' ? false : expected;
  assert.deepStrictEqual(
    statusData[field],
    expectedVal,
    `"${slug}" 的 ${field} 不正確：預期 ${JSON.stringify(expectedVal)}，實際 ${JSON.stringify(statusData[field])}`,
  );
});

Then(/^查詢結果中 "([^"]+)" 的 (\w+) 應為 true$/, async function (this: CustomWorld, slug: string, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, Record<string, unknown>>;
  const statusData = data[slug];
  assert.ok(statusData !== undefined, `查詢結果中找不到 "${slug}"`);
  assert.deepStrictEqual(statusData[field], true, `"${slug}" 的 ${field} 不正確：預期 true，實際 ${JSON.stringify(statusData[field])}`);
});

Then(/^查詢結果中 "([^"]+)" 的 (\w+) 應為 false$/, async function (this: CustomWorld, slug: string, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, Record<string, unknown>>;
  const statusData = data[slug];
  assert.ok(statusData !== undefined, `查詢結果中找不到 "${slug}"`);
  assert.deepStrictEqual(statusData[field], false, `"${slug}" 的 ${field} 不正確：預期 false，實際 ${JSON.stringify(statusData[field])}`);
});
