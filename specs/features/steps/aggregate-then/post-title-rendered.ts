import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 title rendered 應為 {string}', async function (this: CustomWorld, postId: string, expectedTitle: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  assert.strictEqual(post.title, expectedTitle, `文章 '${postId}' 的 title 應為 '${expectedTitle}'，實際為 '${post.title}'`);
});
