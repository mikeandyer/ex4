import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'DRAFT', '待審': 'PENDING', '已發布': 'PUBLISH',
  '私密': 'PRIVATE', '回收桶': 'TRASH',
};

Then('導航 {string} 的狀態應為 {string}', async function (this: CustomWorld, navId: string, expectedStatus: string) {
  const dbId = this.ids.get(navId);
  if (!dbId) throw new Error(`找不到 '${navId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `導航 '${navId}' 不存在`);

  const expectedDbStatus = statusMap[expectedStatus] ?? expectedStatus;
  assert.strictEqual(post.status, expectedDbStatus, `導航 '${navId}' 的狀態應為 '${expectedDbStatus}'，實際為 '${post.status}'`);
});
