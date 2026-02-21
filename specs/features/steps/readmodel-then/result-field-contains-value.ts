import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果應包含欄位 {string} 包含 {string}', async function (this: CustomWorld, field: string, value: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  assert.ok(field in data, `查詢結果不包含欄位 "${field}"`);
  const fieldValue = data[field];
  if (Array.isArray(fieldValue)) {
    assert.ok(fieldValue.includes(value), `欄位 "${field}" 陣列不包含 "${value}"，目前有: ${fieldValue.join(', ')}`);
  } else if (typeof fieldValue === 'string') {
    assert.ok(fieldValue.includes(value), `欄位 "${field}" 字串不包含 "${value}"，實際為 "${fieldValue}"`);
  } else {
    assert.fail(`欄位 "${field}" 不是陣列或字串，無法驗證是否包含 "${value}"`);
  }
});
