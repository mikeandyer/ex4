import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含欄位 {string} rendered 為 {string}', async function (this: CustomWorld, field: string, expected: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const fieldObj = data[field] as Record<string, unknown>;
  assert.ok(fieldObj, `欄位 "${field}" 不存在`);
  assert.strictEqual(fieldObj.rendered, expected, `${field}.rendered 不正確：預期 "${expected}"，實際 "${fieldObj.rendered}"`);
});
