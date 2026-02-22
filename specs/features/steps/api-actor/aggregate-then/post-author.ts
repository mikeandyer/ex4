import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('文章 {string} 的 author 應為用戶 {string} 的 ID', async function (this: CustomWorld, postId: string, userName: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  let dbUserId = this.ids.get(userName);
  if (!dbUserId) {
    const user = await this.prisma.user.findFirst({ where: { username: userName } });
    if (!user) throw new Error(`找不到用戶 '${userName}' 的 ID`);
    dbUserId = user.id;
    this.ids.set(userName, user.id);
  }

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  assert.strictEqual(post.authorId, dbUserId, `文章 '${postId}' 的 authorId 應為 '${dbUserId}'，實際為 '${post.authorId}'`);
});
