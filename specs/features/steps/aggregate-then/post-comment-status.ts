import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 comment_status 應為 {string}', async function (this: CustomWorld, postId: string, expected: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  assert.strictEqual(post.commentStatus, expected.toUpperCase(), `文章 '${postId}' 的 commentStatus 應為 '${expected.toUpperCase()}'，實際為 '${post.commentStatus}'`);
});
