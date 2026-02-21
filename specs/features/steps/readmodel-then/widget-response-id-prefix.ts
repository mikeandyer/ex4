import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('小工具的 id 應以 {string} 開頭', async function (this: CustomWorld, prefix: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(
    typeof data.id === 'string' && data.id.startsWith(prefix),
    `小工具的 id 應以 "${prefix}" 開頭，實際為 "${data.id}"`
  );
});
