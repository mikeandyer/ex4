import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('查詢結果中第 {int} 篇文章的 title 應包含 raw 欄位', async function (this: CustomWorld, index: number) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const items = (data.items ?? data) as Array<Record<string, unknown>>;
  assert.ok(Array.isArray(items), '查詢結果應為陣列');
  assert.ok(index >= 1 && index <= items.length, `索引 ${index} 超出範圍（共 ${items.length} 篇）`);
  const post = items[index - 1];
  const title = post.title as Record<string, unknown>;
  assert.ok(title, `第 ${index} 篇文章的 title 不存在`);
  assert.ok('raw' in title, `第 ${index} 篇文章的 title 不包含 raw 欄位`);
});
