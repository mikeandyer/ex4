import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的 menu_order 應為 {int}', async function (this: CustomWorld, itemId: string, expectedOrder: number) {
  const dbId = this.ids.get(itemId);
  if (!dbId) throw new Error(`找不到 '${itemId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `選單項目 '${itemId}' 不存在`);

  assert.strictEqual(post.menuOrder, expectedOrder, `選單項目 '${itemId}' 的 menu_order 應為 ${expectedOrder}，實際為 ${post.menuOrder}`);
});
