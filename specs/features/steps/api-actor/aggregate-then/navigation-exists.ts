import { Then } from '@cucumber/cucumber';
import assert from 'node:assert/strict';
import { CustomWorld } from '@support/world';

Then('導航 {string} 應仍然存在', async function (this: CustomWorld, navId: string) {
  const dbId = this.ids.get(navId);
  if (!dbId) throw new Error(`找不到 '${navId}' 的 ID`);

  const post = await this.prisma.post.findUnique({ where: { id: dbId } });
  assert.ok(post, `導航 '${navId}' 應仍然存在，但在資料庫中找不到`);
});
