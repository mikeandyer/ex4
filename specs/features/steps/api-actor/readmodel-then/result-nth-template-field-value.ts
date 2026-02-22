import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('第 {int} 個範本應包含欄位 {string} 為 {string}', async function (this: CustomWorld, nth: number, fieldName: string, expectedValue: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items[nth - 1];
  assert.ok(item, `第 ${nth} 個範本不存在`);
  assert.strictEqual(String(item[fieldName]), expectedValue, `欄位 '${fieldName}' 不正確：預期 '${expectedValue}'，實際 '${item[fieldName]}'`);
});

Then('第 {int} 個範本應包含欄位 {string} 為 {int}', async function (this: CustomWorld, nth: number, fieldName: string, expectedValue: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items[nth - 1];
  assert.ok(item, `第 ${nth} 個範本不存在`);
  assert.strictEqual(Number(item[fieldName]), expectedValue, `欄位 '${fieldName}' 不正確：預期 ${expectedValue}，實際 ${item[fieldName]}`);
});
