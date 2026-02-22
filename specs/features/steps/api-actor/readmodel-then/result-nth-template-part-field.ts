import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('第 {int} 個模板組件的 {word} 應為 {string}', async function (this: CustomWorld, nth: number, fieldName: string, expectedValue: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items[nth - 1];
  assert.ok(item, `第 ${nth} 個模板組件不存在`);
  assert.strictEqual(String(item[fieldName]), expectedValue, `欄位 '${fieldName}' 不正確`);
});
