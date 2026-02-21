import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導航的 date 不為空', async function (this: CustomWorld) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const navId = data.id as string;
  assert.ok(navId, '查詢結果中沒有 id 欄位');

  const post = await this.prisma.post.findUnique({ where: { id: navId } });
  assert.ok(post, `導航 '${navId}' 不存在`);

  assert.ok(post.publishedAt != null, `導航的 date 不應為空`);
});
