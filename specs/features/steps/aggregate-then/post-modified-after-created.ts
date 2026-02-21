import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 modified 應晚於建立時間', async function (this: CustomWorld, postId: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  assert.ok(
    post.updatedAt.getTime() > post.createdAt.getTime(),
    `文章 '${postId}' 的 updatedAt (${post.updatedAt.toISOString()}) 應晚於 createdAt (${post.createdAt.toISOString()})`,
  );
});
