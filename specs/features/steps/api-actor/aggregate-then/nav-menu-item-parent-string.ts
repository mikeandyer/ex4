import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的 parent 應為 {string}', async function (this: CustomWorld, itemId: string, expectedParentId: string) {
  const dbId = this.ids.get(itemId);
  if (!dbId) throw new Error(`找不到 '${itemId}' 的 ID`);

  const parentDbId = this.ids.get(expectedParentId);
  if (!parentDbId) throw new Error(`找不到父項 '${expectedParentId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `選單項目 '${itemId}' 不存在`);

  assert.strictEqual(post.parentId, parentDbId, `選單項目 '${itemId}' 的 parent 應為 '${parentDbId}'，實際為 '${post.parentId}'`);
});
