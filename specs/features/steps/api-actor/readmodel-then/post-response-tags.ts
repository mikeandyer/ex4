import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章的 tags 應包含 {string}', async function (this: CustomWorld, tagName: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const tags = data.tags as number[];
  assert.ok(Array.isArray(tags), 'tags 應為陣列');
  const tagId = this.ids.get(tagName);
  assert.ok(tagId, `找不到標籤 "${tagName}" 的 ID`);
  assert.ok(
    tags.map(String).includes(String(tagId)),
    `tags 應包含 ${tagId}，實際 [${tags}]`,
  );
});
