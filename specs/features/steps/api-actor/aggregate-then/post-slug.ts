import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 slug 應為 {string}', async function (this: CustomWorld, postId: string, expectedSlug: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  assert.strictEqual(post.slug, expectedSlug, `文章 '${postId}' 的 slug 應為 '${expectedSlug}'，實際為 '${post.slug}'`);
});
