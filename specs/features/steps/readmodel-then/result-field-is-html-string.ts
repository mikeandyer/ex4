import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 {string} 應為 HTML 字串', async function (this: CustomWorld, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const value = data[field];
  assert.ok(typeof value === 'string', `欄位 "${field}" 應為字串，實際型別 ${typeof value}`);
  assert.ok(/<[^>]+>/.test(value as string), `欄位 "${field}" 應包含 HTML 標籤，實際值: "${value}"`);
});
