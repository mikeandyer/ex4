import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'DRAFT',
  '待審': 'PENDING',
  '已發布': 'PUBLISH',
  '私密': 'PRIVATE',
  '排程': 'FUTURE',
  '回收桶': 'TRASH',
};

Then('文章 {string} 的狀態應為 {string}', async function (this: CustomWorld, postId: string, expectedStatus: string) {
  const dbPostId = this.ids.get(postId);
  if (!dbPostId) throw new Error(`找不到文章 '${postId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbPostId } });
  assert.ok(post, `文章 '${postId}' 不存在`);

  const expected = statusMap[expectedStatus] ?? expectedStatus;
  assert.strictEqual(post.status, expected, `文章 '${postId}' 的狀態應為 '${expected}'，實際為 '${post.status}'`);
});
