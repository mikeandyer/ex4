import { Then } from '@cucumber/cucumber';
import { CustomWorld } from '@support/world';
import assert from 'assert';

Then('查詢結果中第 {int} 個模板組件的 content 應包含 raw 欄位', async function (this: CustomWorld, nth: number) {
  assert.ok(this.queryResult !== null && this.queryResult !== undefined, '沒有查詢結果');
  const items = this.queryResult as Record<string, unknown>[];
  assert.ok(Array.isArray(items), '查詢結果不是陣列');
  const item = items[nth - 1];
  assert.ok(item, `第 ${nth} 個模板組件不存在`);
  const content = item['content'] as Record<string, unknown>;
  assert.ok(content && 'raw' in content, `模板組件的 content 不包含 raw 欄位`);
});
