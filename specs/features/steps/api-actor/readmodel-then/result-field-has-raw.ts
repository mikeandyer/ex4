import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果的 {word} 應包含 raw 欄位', async function (this: CustomWorld, field: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const fieldObj = data[field] as Record<string, unknown>;
  assert.ok(fieldObj, `欄位 "${field}" 不存在`);
  assert.ok('raw' in fieldObj, `欄位 "${field}" 應包含 raw 屬性`);
});
