import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 {word} 應為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  // Resolve test-label IDs (e.g. "GS-001") to their actual DB UUIDs when applicable
  const resolvedExpected = this.ids.get(expected) ?? expected;
  assert.strictEqual(String(data[field]), resolvedExpected, `欄位 "${field}" 不正確：預期 "${resolvedExpected}"，實際 "${data[field]}"`);
});
