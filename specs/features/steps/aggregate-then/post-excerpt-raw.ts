import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 excerpt raw 應為 {string}', async function (this: CustomWorld, postId: string, expectedExcerpt: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  assert.strictEqual(post.excerpt, expectedExcerpt, `文章 '${postId}' 的 excerpt 應為 '${expectedExcerpt}'，實際為 '${post.excerpt}'`);
});
