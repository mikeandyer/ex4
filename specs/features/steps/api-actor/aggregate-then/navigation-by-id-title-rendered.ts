import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導航 {string} 的 title rendered 應為 {string}', async function (this: CustomWorld, navId: string, expectedTitle: string) {
  const dbId = this.ids.get(navId);
  if (!dbId) throw new Error(`找不到 '${navId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `導航 '${navId}' 不存在`);

  assert.strictEqual(post.title, expectedTitle, `導航 '${navId}' 的 title rendered 應為 '${expectedTitle}'，實際為 '${post.title}'`);
});
