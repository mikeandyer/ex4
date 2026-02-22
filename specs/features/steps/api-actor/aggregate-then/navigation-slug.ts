import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導航的 slug 應為 {string}', async function (this: CustomWorld, expectedSlug: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const navId = data.id as string;
  assert.ok(navId, '查詢結果中沒有 id 欄位');

  const post = await this.prisma.post.findUnique({ where: { id: navId } });
  assert.ok(post, `導航 '${navId}' 不存在`);

  assert.strictEqual(post.slug, expectedSlug, `導航的 slug 應為 '${expectedSlug}'，實際為 '${post.slug}'`);
});
