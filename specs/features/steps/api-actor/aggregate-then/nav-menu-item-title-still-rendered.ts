import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('選單項目 {string} 的 title rendered 應仍為 {string}', async function (this: CustomWorld, itemId: string, expectedTitle: string) {
  const dbId = this.ids.get(itemId);
  if (!dbId) throw new Error(`找不到 '${itemId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `選單項目 '${itemId}' 不存在`);

  assert.strictEqual(post.title, expectedTitle, `選單項目 '${itemId}' 的 title rendered 應仍為 '${expectedTitle}'，實際為 '${post.title}'`);
});
