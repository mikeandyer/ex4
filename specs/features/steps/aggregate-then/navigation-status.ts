import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

const statusMap: Record<string, string> = {
  '草稿': 'DRAFT', '待審': 'PENDING', '已發布': 'PUBLISH',
  '私密': 'PRIVATE', '回收桶': 'TRASH',
};

Then('導航的狀態應為 {string}', async function (this: CustomWorld, expectedStatus: string) {
  assert.ok(this.queryResult, '沒有查詢結果');
  const data = this.queryResult as Record<string, unknown>;
  const navId = data.id as string;
  assert.ok(navId, '查詢結果中沒有 id 欄位');

  const post = await this.prisma.post.findUnique({ where: { id: navId } });
  assert.ok(post, `導航 '${navId}' 不存在`);

  const expectedDbStatus = statusMap[expectedStatus] ?? expectedStatus;
  assert.strictEqual(post.status, expectedDbStatus, `導航的狀態應為 '${expectedDbStatus}'，實際為 '${post.status}'`);
});
