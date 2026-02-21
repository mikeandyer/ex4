import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('系統中應不存在文章 {string}', async function (this: CustomWorld, postId: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.strictEqual(post, null, `文章 '${postId}' 應不存在，但在資料庫中找到了`);
});
