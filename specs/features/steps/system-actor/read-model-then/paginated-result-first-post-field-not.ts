import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

function getNested(obj: unknown, path: string): unknown {
  const parts = path.split('.');
  let cur: unknown = obj;
  for (const p of parts) {
    if (cur == null || typeof cur !== 'object') return undefined;
    cur = (cur as Record<string, unknown>)[p];
  }
  return cur;
}

Then('分頁結果第一篇文章不應包含欄位 {string}', async function (this: CustomWorld, fieldName: string) {
  const data = this.queryResult ?? this.lastResult;
  assert.ok(data, '沒有查詢結果');
  const result = data as { items?: unknown[] };
  const items = result.items ?? [];
  assert.ok(items.length > 0, '分頁結果無文章');
  const first = items[0];
  const val = getNested(first, fieldName);
  assert.ok(val === undefined, `第一篇文章不應包含欄位 "${fieldName}"`);
});
