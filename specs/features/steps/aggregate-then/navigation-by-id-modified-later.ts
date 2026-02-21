import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導航 {string} 的 modified 應晚於建立時間', async function (this: CustomWorld, navId: string) {
  const dbId = this.ids.get(navId);
  if (!dbId) throw new Error(`找不到 '${navId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `導航 '${navId}' 不存在`);

  assert.ok(
    post.updatedAt.getTime() > post.createdAt.getTime(),
    `導航 '${navId}' 的 modified (${post.updatedAt.toISOString()}) 應晚於建立時間 (${post.createdAt.toISOString()})`,
  );
});
