import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('用戶的 meta 應包含 {string} 為 {string}', async function (this: CustomWorld, key: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const result = this.queryResult as Record<string, unknown>;
  const meta = result['meta'] as Record<string, unknown>;
  assert.ok(meta, '用戶回應不包含 meta 欄位');
  assert.strictEqual(String(meta[key]), expected, `用戶的 meta.${key} 應為 "${expected}"`);
});
