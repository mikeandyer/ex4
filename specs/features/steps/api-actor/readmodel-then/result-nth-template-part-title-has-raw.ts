import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('查詢結果中第 {int} 個模板組件的 title 應包含 raw 欄位', async function (this: CustomWorld, nth: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items[nth - 1];
  assert.ok(item, `第 ${nth} 個模板組件不存在`);
  const title = item['title'] as Record<string, unknown>;
  assert.ok(title && 'raw' in title, `模板組件的 title 不包含 raw 欄位`);
});
