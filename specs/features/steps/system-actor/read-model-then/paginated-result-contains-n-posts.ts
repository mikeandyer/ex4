import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('分頁結果應包含 {int} 篇文章', async function (this: CustomWorld, expected: number) {
  const data = this.queryResult ?? this.lastResult;
  assert.ok(data, '沒有查詢結果');
  const result = data as { items?: unknown[] };
  const items = result.items ?? [];
  assert.strictEqual(items.length, expected, `分頁結果應包含 ${expected} 篇文章，實際 ${items.length}`);
});
