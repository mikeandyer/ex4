import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('查詢結果中第 {int} 個模板組件應包含欄位 {string}', async function (this: CustomWorld, nth: number, fieldName: string) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items[nth - 1];
  assert.ok(item, `第 ${nth} 個模板組件不存在`);
  assert.ok(fieldName in item, `模板組件不包含欄位 '${fieldName}'`);
});
