import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then(
  '查詢結果不應包含文章 {string}',
  async function (this: CustomWorld, postIdRef: string) {
    const data = this.queryResult ?? this.lastResult;
    assert.ok(data, '沒有查詢結果');
    const result = data as { items?: { id?: string }[] };
    const postId = this.ids.get(postIdRef) ?? postIdRef;
    const items = result.items ?? (Array.isArray(result) ? result : [result]);
    const found = items.some((item) => (item as { id?: string }).id === postId);
    assert.ok(!found, `查詢結果不應包含文章 ${postIdRef}`);
  },
);
