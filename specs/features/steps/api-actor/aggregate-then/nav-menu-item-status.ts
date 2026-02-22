import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'DRAFT', '待審': 'PENDING', '已發布': 'PUBLISH',
  '私密': 'PRIVATE', '回收桶': 'TRASH',
  'publish': 'PUBLISH', 'draft': 'DRAFT', 'pending': 'PENDING',
  'private': 'PRIVATE', 'trash': 'TRASH',
};

Then('選單項目 {string} 的 status 應為 {string}', async function (this: CustomWorld, itemId: string, expectedStatus: string) {
  const dbId = this.ids.get(itemId);
  if (!dbId) throw new Error(`找不到 '${itemId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `選單項目 '${itemId}' 不存在`);

  const expectedDbStatus = statusMap[expectedStatus] ?? expectedStatus;
  assert.strictEqual(post.status, expectedDbStatus, `選單項目 '${itemId}' 的 status 應為 '${expectedDbStatus}'，實際為 '${post.status}'`);
});
